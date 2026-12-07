#!/usr/bin/env python3
"""Generate RARS-compatible RISC-V assembly tests from riscv-software-src/riscv-tests."""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

UPSTREAM_REPO_URL = "https://github.com/riscv-software-src/riscv-tests.git"

SUITES: list[tuple[str, int, int]] = [
    ("rv32ui", 32, 40),
    ("rv32um", 32, 8),
    ("rv32uf", 32, 11),
    ("rv32ud", 32, 10),
    ("rv64ui", 64, 52),
    ("rv64um", 64, 13),
    ("rv64uf", 64, 11),
    ("rv64ud", 64, 12),
]

EXCLUDED_TESTS: dict[str, str] = {
    "ma_data": "Expects unaligned memory accesses to succeed without trapping, whereas RARS enforces strict alignment and raises AddressErrorException.",
    "fence_i": "Places executable instructions inside .data and jumps to them, whereas RARS strictly separates .text and .data even when self-modifying code is enabled.",
    "fence": "Uses fence rw, rw / fence.tso / raw .word in .text, which RARS's current FENCE instruction parser does not accept.",
}

U64_MASK = (1 << 64) - 1
U32_MASK = (1 << 32) - 1

RISCV_TEST_H = """\
#ifndef _RARS_RISCV_TEST_H
#define _RARS_RISCV_TEST_H

#define RVTEST_RV32U
#define RVTEST_RV64U
#define RVTEST_RV32UF
#define RVTEST_RV64UF
#define RVTEST_FP_ENABLE
#define EXTRA_INIT

#define TESTNUM gp

#define RVTEST_CODE_BEGIN .text; .globl main; main:
#define RVTEST_CODE_END

#define RVTEST_PASS li a0, 42; li a7, 93; ecall
#define RVTEST_FAIL li a0, 1; li a7, 93; ecall

#define TEST_PASSFAIL bne x0, TESTNUM, pass; fail: RVTEST_FAIL; pass: RVTEST_PASS

#define RVTEST_DATA_BEGIN .data
#define RVTEST_DATA_END
#define TEST_DATA

#endif
"""

INTEGER_DIRECTIVES = {".byte", ".half", ".word", ".dword", ".align", ".space"}
FLOAT_DIRECTIVES = {".float", ".double"}

RTYPE_TO_ITYPE = {
    "add": "addi",
    "addw": "addiw",
    "and": "andi",
    "or": "ori",
    "xor": "xori",
    "slt": "slti",
    "sltu": "sltiu",
    "sll": "slli",
    "srl": "srli",
    "sra": "srai",
    "sllw": "slliw",
    "srlw": "srliw",
    "sraw": "sraiw",
}

INVERTED_BRANCH = {
    "beq": "bne",
    "bne": "beq",
    "blt": "bge",
    "bge": "blt",
    "bltu": "bgeu",
    "bgeu": "bltu",
    "beqz": "bnez",
    "bnez": "beqz",
    "blez": "bgtz",
    "bgtz": "blez",
    "bltz": "bgez",
    "bgez": "bltz",
    "bgt": "ble",
    "ble": "bgt",
    "bgtu": "bleu",
    "bleu": "bgtu",
}


class CExprError(ValueError):
    """Raised when a token stream is not a pure constant C integer expression."""


class CIntExprParser:
    """Recursive-descent parser for 64-bit C/GAS integer constant expressions."""

    _TOKEN_RE = re.compile(
        r"\s*(?:"
        r"(0[xX][0-9a-fA-F]+|0[bB][01]+|[0-9]+)"
        r"|(<<|>>|<=|>=|==|!=|&&|\|\|)"
        r"|([()+\-~!*/%<>&^|])"
        r"|(\S)"
        r")"
    )

    def __init__(self, text: str) -> None:
        self.tokens: list[tuple[str, str]] = []
        pos = 0
        while pos < len(text):
            if text[pos].isspace():
                pos += 1
                continue
            m = self._TOKEN_RE.match(text, pos)
            if not m:
                raise CExprError(f"Unexpected char at {pos}: {text!r}")
            num, op2, op1, bad = m.groups()
            if bad is not None:
                raise CExprError(f"Non-constant token {bad!r} in {text!r}")
            if num is not None:
                self.tokens.append(("NUM", num))
            else:
                op = op2 if op2 is not None else op1
                self.tokens.append((op, op))
            pos = m.end()
        if not self.tokens:
            raise CExprError("Empty expression")
        self.idx = 0

    def peek(self) -> tuple[str, str] | None:
        return self.tokens[self.idx] if self.idx < len(self.tokens) else None

    def consume(self, expected: str | None = None) -> tuple[str, str]:
        tok = self.peek()
        if tok is None or (expected is not None and tok[0] != expected):
            raise CExprError(f"Expected {expected}, got {tok}")
        self.idx += 1
        return tok

    @staticmethod
    def _to_s64(val: int) -> int:
        val &= U64_MASK
        return val - (1 << 64) if val >= (1 << 63) else val

    def parse(self) -> int:
        val = self.parse_lor()
        if self.peek() is not None:
            raise CExprError(f"Trailing token: {self.peek()}")
        return val & U64_MASK

    def parse_lor(self) -> int:
        val = self.parse_land()
        while self.peek() and self.peek()[0] == "||":
            self.consume()
            rhs = self.parse_land()
            val = 1 if (val or rhs) else 0
        return val

    def parse_land(self) -> int:
        val = self.parse_bor()
        while self.peek() and self.peek()[0] == "&&":
            self.consume()
            rhs = self.parse_bor()
            val = 1 if (val and rhs) else 0
        return val

    def parse_bor(self) -> int:
        val = self.parse_bxor()
        while self.peek() and self.peek()[0] == "|":
            self.consume()
            val = (val | self.parse_bxor()) & U64_MASK
        return val

    def parse_bxor(self) -> int:
        val = self.parse_band()
        while self.peek() and self.peek()[0] == "^":
            self.consume()
            val = (val ^ self.parse_band()) & U64_MASK
        return val

    def parse_band(self) -> int:
        val = self.parse_eq()
        while self.peek() and self.peek()[0] == "&":
            self.consume()
            val = (val & self.parse_eq()) & U64_MASK
        return val

    def parse_eq(self) -> int:
        val = self.parse_rel()
        while self.peek() and self.peek()[0] in ("==", "!="):
            op = self.consume()[0]
            rhs = self.parse_rel()
            val = int(val == rhs) if op == "==" else int(val != rhs)
        return val

    def parse_rel(self) -> int:
        val = self.parse_shift()
        while self.peek() and self.peek()[0] in ("<", "<=", ">", ">="):
            op = self.consume()[0]
            rhs = self.parse_shift()
            lv, rv = self._to_s64(val), self._to_s64(rhs)
            if op == "<":
                val = int(lv < rv)
            elif op == "<=":
                val = int(lv <= rv)
            elif op == ">":
                val = int(lv > rv)
            else:
                val = int(lv >= rv)
        return val

    def parse_shift(self) -> int:
        val = self.parse_add()
        while self.peek() and self.peek()[0] in ("<<", ">>"):
            op = self.consume()[0]
            rhs = self.parse_add() & 63
            if op == "<<":
                val = (val << rhs) & U64_MASK
            else:
                # GAS evaluates expressions as 64-bit unsigned (logical right shift).
                val = (val & U64_MASK) >> rhs
        return val

    def parse_add(self) -> int:
        val = self.parse_mul()
        while self.peek() and self.peek()[0] in ("+", "-"):
            op = self.consume()[0]
            rhs = self.parse_mul()
            val = (val + rhs) & U64_MASK if op == "+" else (val - rhs) & U64_MASK
        return val

    def parse_mul(self) -> int:
        val = self.parse_unary()
        while self.peek() and self.peek()[0] in ("*", "/", "%"):
            op = self.consume()[0]
            rhs = self.parse_unary()
            if op == "*":
                val = (val * rhs) & U64_MASK
            else:
                lv, rv = self._to_s64(val), self._to_s64(rhs)
                if rv == 0:
                    raise CExprError("Division by zero")
                if op == "/":
                    q = int(abs(lv) // abs(rv))
                    val = (-q if (lv < 0) ^ (rv < 0) else q) & U64_MASK
                else:
                    q = int(abs(lv) // abs(rv))
                    rem = lv - (-q if (lv < 0) ^ (rv < 0) else q) * rv
                    val = rem & U64_MASK
        return val

    def parse_unary(self) -> int:
        tok = self.peek()
        if tok and tok[0] in ("+", "-", "~", "!"):
            op = self.consume()[0]
            sub = self.parse_unary()
            if op == "+":
                return sub & U64_MASK
            if op == "-":
                return (-sub) & U64_MASK
            if op == "~":
                return (~sub) & U64_MASK
            return 1 if (sub & U64_MASK) == 0 else 0
        return self.parse_primary()

    def parse_primary(self) -> int:
        tok = self.peek()
        if tok is None:
            raise CExprError("Unexpected end of expression")
        if tok[0] == "(":
            self.consume("(")
            val = self.parse_lor()
            self.consume(")")
            return val
        if tok[0] == "NUM":
            lit = self.consume("NUM")[1]
            if lit.lower().startswith("0x"):
                return int(lit, 16) & U64_MASK
            if lit.lower().startswith("0b"):
                return int(lit, 2) & U64_MASK
            if len(lit) > 1 and lit.startswith("0"):
                return int(lit, 8) & U64_MASK
            return int(lit, 10) & U64_MASK
        raise CExprError(f"Unexpected token {tok}")


def eval_c_int_expr(text: str) -> int | None:
    """Return unsigned 64-bit int if text is a pure constant C integer expression, else None."""
    try:
        return CIntExprParser(text).parse()
    except CExprError:
        return None


def to_s64(u64: int) -> int:
    u64 &= U64_MASK
    return u64 - (1 << 64) if u64 >= (1 << 63) else u64


def to_s32(u32: int) -> int:
    u32 &= U32_MASK
    return u32 - (1 << 32) if u32 >= (1 << 31) else u32


def format_rars_int(u64: int, *, context: str, xlen: int, raw_expr: str) -> str:
    """Format an evaluated 64-bit constant so RARS tokenizes it with exact bit-width semantics."""
    u64 &= U64_MASK
    s64 = to_s64(u64)
    prefer_hex = any(c in raw_expr for c in ("0x", "0X", "<<", ">>", "|", "&", "^", "~"))

    if context in (".word", ".half", ".byte"):
        u32 = u64 & U32_MASK
        s32 = to_s32(u32)
        if -2048 <= s32 <= 2047 and not prefer_hex:
            return str(s32)
        if u32 >= 0x80000000 or prefer_hex:
            return f"0x{u32:08x}"
        return str(s32)

    if context == ".dword":
        if -2048 <= s64 <= 2047 and not prefer_hex:
            return str(s64)
        if -2147483648 <= s64 <= 2147483647 and not prefer_hex:
            return str(s64)
        return f"0x{u64:016x}"

    if context in (".align", ".space"):
        return str(s64)

    if context == "lui":
        return f"0x{u64 & 0xFFFFF:05x}"

    if context == "li":
        if xlen == 32:
            u32 = u64 & U32_MASK
            s32 = to_s32(u32)
            if -2048 <= s32 <= 2047:
                return str(s32)
            return f"0x{u32:08x}"
        # RV64: values outside signed 32-bit [-2^31, 2^31 - 1] (including 0x0000000080000000)
        # MUST be 16-hex-digit literals so RARS parses them as INTEGER_64 instead of sign-extending.
        if -2048 <= s64 <= 2047:
            return str(s64)
        if 0 <= s64 <= 0x7FFFFFFF:
            return f"0x{s64:08x}"
        return f"0x{u64:016x}"

    # Default instruction immediate / offset / shift amount / CSR uimm
    return str(s64)


def split_statements(raw_text: str) -> list[tuple[str, str]]:
    """Split lines on `;` outside comments and quotes, returning (code, comment) pairs."""
    statements: list[tuple[str, str]] = []
    for line in raw_text.splitlines():
        in_quotes = False
        escaped = False
        buf: list[str] = []
        i = 0
        n = len(line)
        while i < n:
            ch = line[i]
            if escaped:
                buf.append(ch)
                escaped = False
                i += 1
                continue
            if ch == "\\" and in_quotes:
                buf.append(ch)
                escaped = True
                i += 1
                continue
            if ch == '"':
                in_quotes = not in_quotes
                buf.append(ch)
                i += 1
                continue
            if not in_quotes and ch == "#":
                code = "".join(buf).strip()
                comment = line[i:].rstrip()
                statements.append((code, comment))
                buf = []
                break
            if not in_quotes and ch == ";":
                code = "".join(buf).strip()
                if code:
                    statements.append((code, ""))
                buf = []
                i += 1
                continue
            buf.append(ch)
            i += 1
        else:
            code = "".join(buf).strip()
            if code:
                statements.append((code, ""))
            elif not line.strip():
                statements.append(("", ""))
    return statements


def normalize_sections_and_directives(
    statements: list[tuple[str, str]],
) -> list[tuple[str, str]]:
    """Convert .pushsection/.popsection, .quad, .option, and expand .rept/.endr blocks."""
    # First expand .rept ... .endr blocks (supports nesting).
    expanded: list[tuple[str, str]] = []
    rept_stack: list[tuple[int, list[tuple[str, str]]]] = []

    for code, comment in statements:
        m_rept = re.match(r"^\.rept\s+(.+)$", code)
        if m_rept:
            count = eval_c_int_expr(m_rept.group(1))
            if count is None:
                raise ValueError(f"Cannot evaluate .rept count: {code}")
            rept_stack.append((int(count), []))
            continue
        if code == ".endr":
            if not rept_stack:
                raise ValueError("Unmatched .endr")
            count, block = rept_stack.pop()
            target = rept_stack[-1][1] if rept_stack else expanded
            for _ in range(count):
                target.extend(block)
            continue
        if rept_stack:
            rept_stack[-1][1].append((code, comment))
        else:
            expanded.append((code, comment))

    if rept_stack:
        raise ValueError("Unclosed .rept block")

    # Convert sections and legacy directives.
    section_stack: list[str] = [".text"]
    current_section = ".text"
    out: list[tuple[str, str]] = []

    for code, comment in expanded:
        if not code:
            out.append((code, comment))
            continue

        # Strip GCC assembler .option directives (not supported in RARS).
        if re.match(r"^\.option\b", code):
            continue

        m_push = re.match(r"^\.pushsection\s+(\.\S+)(?:,.*)?$", code)
        if m_push:
            section_stack.append(current_section)
            current_section = m_push.group(1)
            out.append((current_section, comment))
            continue

        if code == ".popsection":
            current_section = section_stack.pop() if section_stack else ".text"
            out.append((current_section, comment))
            continue

        if code in (".text", ".data"):
            current_section = code

        if re.match(r"^\.quad\b", code):
            code = re.sub(r"^\.quad\b", ".dword", code)

        out.append((code, comment))

    return out


def split_multiple_labels(statements: list[tuple[str, str]]) -> list[tuple[str, str]]:
    """Ensure at most one label definition per statement line (RARS requirement)."""
    out: list[tuple[str, str]] = []
    label_re = re.compile(r"^([A-Za-z0-9_.]+:)\s*(.+)$")
    for code, comment in statements:
        if not code:
            out.append((code, comment))
            continue
        pending_comment = comment
        cur = code
        while True:
            m = label_re.match(cur)
            if not m:
                out.append((cur, pending_comment))
                break
            lbl, rest = m.group(1), m.group(2).strip()
            # If rest starts with another label, split the first label onto its own line.
            if re.match(r"^[A-Za-z0-9_.]+:", rest):
                out.append((lbl, ""))
                cur = rest
            else:
                out.append((f"{lbl} {rest}" if rest else lbl, pending_comment))
                break
    return out


def rewrite_local_labels(statements: list[tuple[str, str]]) -> list[tuple[str, str]]:
    """Rewrite GNU numeric local labels (1:, 1b, 1f, ...) into unique named labels."""
    defs_by_num: dict[str, list[tuple[int, str]]] = {}
    occ_counts: dict[str, int] = {}
    def_re = re.compile(r"^(\d+):(.*)$")

    # Pass 1: assign unique names to every numeric label definition.
    renamed_defs: list[tuple[str, str]] = []
    for idx, (code, comment) in enumerate(statements):
        m = def_re.match(code)
        if m:
            num = m.group(1)
            rest = m.group(2).strip()
            occ = occ_counts.get(num, 0)
            occ_counts[num] = occ + 1
            unique_name = f"_L{num}_{occ}"
            defs_by_num.setdefault(num, []).append((idx, unique_name))
            new_code = f"{unique_name}: {rest}" if rest else f"{unique_name}:"
            renamed_defs.append((new_code, comment))
        else:
            renamed_defs.append((code, comment))

    # Pass 2: resolve backward (b) and forward (f) local label references per line.
    ref_re = re.compile(r"(?<![A-Za-z0-9_.])(\d+)([bf])(?![A-Za-z0-9_])")
    resolved: list[tuple[str, str]] = []
    for idx, (code, comment) in enumerate(renamed_defs):
        if not code:
            resolved.append((code, comment))
            continue

        def _replace(match: re.Match[str]) -> str:
            num, direction = match.group(1), match.group(2)
            candidates = defs_by_num.get(num, [])
            if direction == "b":
                prior = [name for def_idx, name in candidates if def_idx <= idx]
                if not prior:
                    raise ValueError(f"Unresolved backward local label {num}b at line {idx}")
                return prior[-1]
            nxt = [name for def_idx, name in candidates if def_idx > idx]
            if not nxt:
                raise ValueError(f"Unresolved forward local label {num}f at line {idx}")
            return nxt[0]

        # Replace only outside double-quoted strings.
        parts = re.split(r'("(?:\\.|[^"\\])*")', code)
        for p_idx in range(0, len(parts), 2):
            parts[p_idx] = ref_re.sub(_replace, parts[p_idx])
        resolved.append(("".join(parts), comment))

    return resolved


def split_operands(rest: str) -> list[str]:
    """Split comma-separated operands while respecting parentheses and quotes."""
    ops: list[str] = []
    depth = 0
    in_quotes = False
    escaped = False
    buf: list[str] = []
    for ch in rest:
        if escaped:
            buf.append(ch)
            escaped = False
            continue
        if ch == "\\" and in_quotes:
            buf.append(ch)
            escaped = True
            continue
        if ch == '"':
            in_quotes = not in_quotes
            buf.append(ch)
            continue
        if not in_quotes:
            if ch == "(":
                depth += 1
            elif ch == ")":
                depth = max(0, depth - 1)
            elif ch == "," and depth == 0:
                ops.append("".join(buf).strip())
                buf = []
                continue
        buf.append(ch)
    tail = "".join(buf).strip()
    if tail:
        ops.append(tail)
    return ops


def emit_addi_offset(reg: str, offset: int) -> list[str]:
    """Break an arbitrary signed offset into 12-bit addi chunks on reg."""
    stmts: list[str] = []
    rem = offset
    while rem != 0:
        if rem > 2047:
            step = 2047
        elif rem < -2048:
            step = -2048
        else:
            step = rem
        stmts.append(f"addi {reg}, {reg}, {step}")
        rem -= step
    return stmts


def transform_lla_and_expressions(
    statements: list[tuple[str, str]],
    xlen: int,
) -> list[tuple[str, str]]:
    """Replace lla->la, expand label+offset in la, and evaluate C arithmetic expressions."""
    out: list[tuple[str, str]] = []
    lbl_prefix_re = re.compile(r"^([A-Za-z_.$][A-Za-z0-9_.$]*:)\s*(.*)$")
    la_offset_re = re.compile(r"^([A-Za-z_.$][A-Za-z0-9_.$]*)\s*([+-])\s*(.+)$")
    mem_op_re = re.compile(r"^(.+?)\(\s*([A-Za-z0-9_]+)\s*\)$")

    for code, comment in statements:
        if not code:
            out.append((code, comment))
            continue

        lbl_prefix = ""
        body = code
        m_lbl = lbl_prefix_re.match(code)
        if m_lbl:
            lbl_prefix = m_lbl.group(1)
            body = m_lbl.group(2).strip()
            if not body:
                out.append((lbl_prefix, comment))
                continue

        parts = body.split(None, 1)
        op = parts[0]
        rest = parts[1].strip() if len(parts) > 1 else ""

        if op == "lla":
            op = "la"

        # Expand `la reg, label +/- offset` because RARS `la` accepts only bare labels.
        if op == "la" and rest:
            operands = split_operands(rest)
            if len(operands) == 2:
                reg, target = operands
                m_off = la_offset_re.match(target)
                if m_off:
                    base_lbl, sign, off_expr = m_off.groups()
                    off_val = eval_c_int_expr(off_expr)
                    if off_val is None:
                        raise ValueError(f"Cannot evaluate la offset in {code!r}")
                    signed_off = to_s64(off_val)
                    if sign == "-":
                        signed_off = -signed_off
                    first_stmt = f"{lbl_prefix} la {reg}, {base_lbl}".strip()
                    out.append((first_stmt, comment))
                    for addi_stmt in emit_addi_offset(reg, signed_off):
                        out.append((addi_stmt, ""))
                    continue

        if not rest:
            out.append((f"{lbl_prefix} {op}".strip(), comment))
            continue

        if op in FLOAT_DIRECTIVES:
            out.append((f"{lbl_prefix} {op} {rest}".strip(), comment))
            continue

        operands = split_operands(rest)
        new_operands: list[str] = []
        for operand in operands:
            # Handle memory operand `expr(base_reg)`
            m_mem = mem_op_re.match(operand)
            if m_mem:
                off_part, base_reg = m_mem.group(1).strip(), m_mem.group(2)
                val = eval_c_int_expr(off_part)
                if val is not None:
                    formatted = format_rars_int(val, context=op, xlen=xlen, raw_expr=off_part)
                    new_operands.append(f"{formatted}({base_reg})")
                    continue

            # Try pure C integer constant expression (unless it looks like a label/reg).
            if not re.match(r"^[A-Za-z_.$][A-Za-z0-9_.$]*$", operand):
                val = eval_c_int_expr(operand)
                if val is not None:
                    ctx = op if op in INTEGER_DIRECTIVES or op in ("li", "lui") else "imm"
                    new_operands.append(format_rars_int(val, context=ctx, xlen=xlen, raw_expr=operand))
                    continue

            new_operands.append(operand)

        if op in RTYPE_TO_ITYPE and len(new_operands) == 3 and eval_c_int_expr(new_operands[2]) is not None:
            op = RTYPE_TO_ITYPE[op]

        rebuilt = f"{op} {', '.join(new_operands)}"
        if lbl_prefix:
            rebuilt = f"{lbl_prefix} {rebuilt}"
        out.append((rebuilt, comment))

    return out


def _estimate_text_bytes(body: str, in_data: bool, xlen: int) -> int:
    """Return a conservative upper bound on emitted text-segment bytes for one statement."""
    if in_data or not body or body.startswith("."):
        return 0
    parts = body.split(None, 1)
    op = parts[0]
    rest = parts[1].strip() if len(parts) > 1 else ""
    if op == "li" and rest:
        ops = split_operands(rest)
        if len(ops) == 2:
            val = eval_c_int_expr(ops[1])
            if val is not None:
                s64 = to_s64(val)
                if -2048 <= s64 <= 2047:
                    return 4
                if xlen == 32 or (-2147483648 <= s64 <= 2147483647):
                    return 8
                return 32
        return 32
    if op in ("la", "call", "tail"):
        return 8
    if op in ("lb", "lh", "lw", "ld", "lhu", "lbu", "sb", "sh", "sw", "sd", "flw", "fld", "fsw", "fsd"):
        ops = split_operands(rest)
        if ops and "(" not in ops[-1]:
            return 8
    return 4


def relax_far_branches(
    statements: list[tuple[str, str]],
    xlen: int,
    max_branch_bytes: int = 3200,
) -> list[tuple[str, str]]:
    """Relax conditional branches whose target may exceed RARS's 12-bit (+/-4KB) B-format range."""
    lbl_prefix_re = re.compile(r"^([A-Za-z_.$][A-Za-z0-9_.$]*):\s*(.*)$")
    skip_idx = 0
    cur = statements

    while True:
        # Compute conservative byte offset of each statement and label in text segment.
        offsets: list[int] = []
        label_offsets: dict[str, int] = {}
        pc = 0
        in_data = False
        for code, _ in cur:
            offsets.append(pc)
            if not code:
                continue
            body = code
            m_lbl = lbl_prefix_re.match(code)
            if m_lbl:
                label_offsets[m_lbl.group(1)] = pc
                body = m_lbl.group(2).strip()
            if body == ".data":
                in_data = True
            elif body == ".text":
                in_data = False
            elif not in_data and body:
                pc += _estimate_text_bytes(body, in_data, xlen)

        changed = False
        nxt: list[tuple[str, str]] = []
        for i, (code, comment) in enumerate(cur):
            if not code:
                nxt.append((code, comment))
                continue
            lbl_prefix = ""
            body = code
            m_lbl = lbl_prefix_re.match(code)
            if m_lbl:
                lbl_prefix = f"{m_lbl.group(1)}:"
                body = m_lbl.group(2).strip()
            parts = body.split(None, 1) if body else []
            op = parts[0] if parts else ""
            rest = parts[1].strip() if len(parts) > 1 else ""
            if op in INVERTED_BRANCH and rest:
                ops = split_operands(rest)
                target = ops[-1]
                target_pc = label_offsets.get(target)
                if target_pc is not None and abs(target_pc - offsets[i]) >= max_branch_bytes:
                    inv_op = INVERTED_BRANCH[op]
                    skip_lbl = f"_far_{skip_idx}"
                    skip_idx += 1
                    inv_args = ", ".join([*ops[:-1], skip_lbl])
                    first = f"{lbl_prefix} {inv_op} {inv_args}".strip()
                    nxt.append((first, comment))
                    nxt.append((f"j {target}", ""))
                    nxt.append((f"{skip_lbl}:", ""))
                    changed = True
                    continue
            nxt.append((code, comment))

        cur = nxt
        if not changed:
            return cur


def format_statements(statements: list[tuple[str, str]]) -> str:
    """Format processed assembly statements cleanly for RARS."""
    lines: list[str] = []
    prev_blank = True
    label_only_re = re.compile(r"^[A-Za-z_.$][A-Za-z0-9_.$]*:$")
    top_directives = {".text", ".data", ".globl", ".global"}

    for code, comment in statements:
        if not code and not comment:
            if not prev_blank:
                lines.append("")
                prev_blank = True
            continue
        prev_blank = False

        if not code:
            lines.append(comment)
            continue

        is_label_only = bool(label_only_re.match(code))
        first_tok = code.split()[0]
        if is_label_only or first_tok in top_directives:
            formatted = code
        elif re.match(r"^[A-Za-z_.$][A-Za-z0-9_.$]*:\s+", code):
            formatted = code
        else:
            formatted = f"  {code}"

        if comment:
            lines.append(f"{formatted} {comment}")
        else:
            lines.append(formatted)

    while lines and lines[-1] == "":
        lines.pop()
    return "\n".join(lines) + "\n"


def postprocess_assembly(raw_text: str, xlen: int) -> str:
    """Run all RARS post-processing passes on gcc -E expanded assembly."""
    stmts = split_statements(raw_text)
    stmts = normalize_sections_and_directives(stmts)
    stmts = split_multiple_labels(stmts)
    stmts = rewrite_local_labels(stmts)
    stmts = transform_lla_and_expressions(stmts, xlen=xlen)
    stmts = relax_far_branches(stmts, xlen=xlen)
    return format_statements(stmts)


def parse_makefrag(makefrag_path: Path) -> list[str]:
    """Extract test names from an upstream Makefrag, excluding unsupported tests."""
    txt = makefrag_path.read_text(encoding="utf-8")
    txt = re.sub(r"\\\r?\n", " ", txt)
    m = re.search(r"_sc_tests\s*=\s*(.+)", txt)
    if not m:
        raise ValueError(f"Could not find *_sc_tests in {makefrag_path}")
    return [name for name in m.group(1).split() if name not in EXCLUDED_TESTS]


def write_custom_headers(inc_dir: Path) -> None:
    """Create custom RARS riscv_test.h and empty stub headers."""
    (inc_dir / "riscv_test.h").write_text(RISCV_TEST_H, encoding="utf-8")
    (inc_dir / "encoding.h").write_text("", encoding="utf-8")
    (inc_dir / "util.h").write_text("", encoding="utf-8")


def preprocess_file(
    src_file: Path,
    xlen: int,
    inc_dir: Path,
    repo_dir: Path,
    suite: str,
) -> str:
    """Run gcc preprocessor on an upstream .S test file."""
    cmd = [
        "gcc",
        "-E",
        "-x",
        "assembler-with-cpp",
        "-P",
        f"-D__riscv_xlen={xlen}",
        "-I",
        str(inc_dir),
        "-I",
        str(repo_dir / "isa" / "macros" / "scalar"),
        "-I",
        str(repo_dir / "isa" / suite),
        str(src_file),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, check=False)
    if res.returncode != 0:
        raise RuntimeError(f"gcc -E failed on {src_file}:\n{res.stderr}")
    return res.stdout


def get_commit_sha(repo_dir: Path) -> str:
    """Return exact git commit SHA of the upstream riscv-tests checkout."""
    res = subprocess.run(
        ["git", "-C", str(repo_dir), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=True,
    )
    return res.stdout.strip()


def write_readme(
    out_dir: Path,
    commit_sha: str,
    counts: dict[str, int],
) -> None:
    """Write provenance and test summary README in src/test/resources/riscv-tests/."""
    total = sum(counts.values())
    rows = "\n".join(f"| `{suite}` | {count} |" for suite, count in counts.items())
    excluded_rows = "\n".join(
        f"- `{suite}/{name}`: {reason}"
        for suite in ("rv32ui", "rv64ui")
        for name, reason in EXCLUDED_TESTS.items()
    )
    content = f"""\
# RISC-V ISA Tests (RARS-Adapted)

Generated from upstream [`riscv-software-src/riscv-tests`]({UPSTREAM_REPO_URL}).

- **Upstream Repository**: `{UPSTREAM_REPO_URL}`
- **Pinned Commit SHA**: `{commit_sha}`
- **License**: See [LICENSE](./LICENSE) (BSD 3-Clause, copied from upstream)
- **Generation Command**:
  ```bash
  uv run python scripts/generate_riscv_tests.py
  ```

## Included Suites ({total} tests)

| Suite | Tests |
| --- | ---: |
{rows}
| **Total** | **{total}** |

## Excluded Tests ({len(EXCLUDED_TESTS) * 2} tests)

The following tests from `rv32ui` and `rv64ui` are excluded due to intentional architectural boundaries in RARS:

{excluded_rows}
"""
    (out_dir / "README.md").write_text(content, encoding="utf-8")


def generate(repo_dir: Path, out_dir: Path) -> tuple[str, dict[str, int]]:
    """Generate all 157 RARS-compatible tests, LICENSE, and README.md."""
    commit_sha = get_commit_sha(repo_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy2(repo_dir / "LICENSE", out_dir / "LICENSE")

    counts: dict[str, int] = {}
    with tempfile.TemporaryDirectory() as inc_tmp:
        inc_dir = Path(inc_tmp)
        write_custom_headers(inc_dir)

        for suite, xlen, expected_count in SUITES:
            makefrag = repo_dir / "isa" / suite / "Makefrag"
            test_names = parse_makefrag(makefrag)
            if len(test_names) != expected_count:
                raise RuntimeError(
                    f"Expected {expected_count} tests in {suite}, got {len(test_names)}: {test_names}"
                )

            suite_out = out_dir / suite
            if suite_out.exists():
                shutil.rmtree(suite_out)
            suite_out.mkdir(parents=True, exist_ok=True)

            for name in test_names:
                src_file = repo_dir / "isa" / suite / f"{name}.S"
                expanded = preprocess_file(src_file, xlen, inc_dir, repo_dir, suite)
                processed = postprocess_assembly(expanded, xlen=xlen)
                (suite_out / f"{name}.s").write_text(processed, encoding="utf-8")

            counts[suite] = len(test_names)

    write_readme(out_dir, commit_sha, counts)
    return commit_sha, counts


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--src-dir",
        type=Path,
        default=None,
        help="Path to existing riscv-tests checkout (skips shallow git clone).",
    )
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=repo_root / "src" / "test" / "resources" / "riscv-tests",
        help="Output directory for generated .s files.",
    )
    args = parser.parse_args()

    if args.src_dir is not None:
        commit_sha, counts = generate(args.src_dir.resolve(), args.out_dir.resolve())
    else:
        with tempfile.TemporaryDirectory() as clone_tmp:
            clone_dir = Path(clone_tmp) / "riscv-tests"
            subprocess.run(
                ["git", "clone", "--depth", "1", UPSTREAM_REPO_URL, str(clone_dir)],
                check=True,
            )
            commit_sha, counts = generate(clone_dir, args.out_dir.resolve())

    total = sum(counts.values())
    print(f"Generated {total} tests from commit {commit_sha}:")
    for suite, count in counts.items():
        print(f"  {suite}: {count}")


if __name__ == "__main__":
    main()
