# See LICENSE for license details.
#*****************************************************************************
# structural.S
#-----------------------------------------------------------------------------
# This test verifies that the FPU correctly obviates structural hazards on its
# writeback port (e.g. fadd followed by fsgnj)
#-----------------------------------------------------------------------
# Helper macros
#-----------------------------------------------------------------------
# We use a macro hack to simpify code generation for various numbers
# of bubble cycles.
#-----------------------------------------------------------------------
# RV64UI MACROS
#-----------------------------------------------------------------------
#-----------------------------------------------------------------------
# Tests for instructions with immediate operand
#-----------------------------------------------------------------------
# RV32 P-extension register-pair immediate-op tests.
# rs1 pair = {x13, x12} (even base), rd pair = {x15, x14}.
# Both halves of result are checked; on mismatch we jump to the same fail
# label as TEST_CASE, so the reported testnum matches.
#-----------------------------------------------------------------------
# Tests for an instruction with register operands
#-----------------------------------------------------------------------
# P-extension vxsat helpers.
# vxsat is a sticky CSR (0x009): set to 1 whenever an instruction saturates,
# never auto-cleared. To verify it deterministically per test we clear it
# before the instruction and check the expected post-value after.
# Using the literal CSR address keeps these macros toolchain-independent.
#-----------------------------------------------------------------------
# Tests for an instruction with register-register operands
#-----------------------------------------------------------------------
# RV32 P-extension register-pair register-register tests.
# rs1 pair = {x13, x12} (even base), rd pair = {x15, x14}, rs2 = x11.
# Both halves of result are checked; on mismatch we jump to the same fail
# label as TEST_CASE, so the reported testnum matches.
#-----------------------------------------------------------------------
# Test memory instructions
#-----------------------------------------------------------------------
#-----------------------------------------------------------------------
# Test jump instructions
#-----------------------------------------------------------------------
#-----------------------------------------------------------------------
# RV64UF MACROS
#-----------------------------------------------------------------------
#-----------------------------------------------------------------------
# Tests floating-point instructions
#-----------------------------------------------------------------------
# 16-bit half precision (float16)
# 32-bit single precision (float)
# 64-bit double precision (double)
#-----------------------------------------------------------------------
# Pass and fail code (assumes test num is in gp)
#-----------------------------------------------------------------------
#-----------------------------------------------------------------------
# Test data section
#-----------------------------------------------------------------------

.text
.globl main
main:
  li x12, 1
  li x2, 0x3ff0000000000000
  li x1, 0x3f800000
test_1: li gp, 1
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_0
  .align 5
_L1_0: fmul.d f4, f2, f2
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_0
  j fail
_L2_0: beq x2, x4, _L2_1
  j fail
_L2_1: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_2: li gp, 2
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_1
  .align 5
_L1_1: fmul.d f4, f2, f2
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_2
  j fail
_L2_2: beq x2, x4, _L2_3
  j fail
_L2_3: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_3: li gp, 3
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_2
  .align 5
_L1_2: fmul.d f4, f2, f2
  nop
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_4
  j fail
_L2_4: beq x2, x4, _L2_5
  j fail
_L2_5: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_4: li gp, 4
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_3
  .align 5
_L1_3: fmul.d f4, f2, f2
  nop
  nop
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_6
  j fail
_L2_6: beq x2, x4, _L2_7
  j fail
_L2_7: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_5: li gp, 5
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_4
  .align 5
_L1_4: fmul.d f4, f2, f2
  nop
  nop
  nop
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_8
  j fail
_L2_8: beq x2, x4, _L2_9
  j fail
_L2_9: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_6: li gp, 6
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_5
  .align 5
_L1_5: fmul.d f4, f2, f2
  nop
  nop
  nop
  nop
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_10
  j fail
_L2_10: beq x2, x4, _L2_11
  j fail
_L2_11: fmv.d.x f2, zero
  fmv.s.x f1, zero
test_7: li gp, 7
  fmv.d.x f4, x0
  fmv.s.x f3, x0
  fmv.d.x f2, x2
  fmv.s.x f1, x1
  j _L1_6
  .align 5
_L1_6: fmul.d f4, f2, f2
  nop
  nop
  nop
  nop
  nop
  nop
  fsgnj.s f3, f1, f1
  fmv.x.d x4, f4
  fmv.x.s x5, f3
  beq x1, x5, _L2_12
  j fail
_L2_12: beq x2, x4, _L2_13
  j fail
_L2_13: fmv.d.x f2, zero
  fmv.s.x f1, zero
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data
