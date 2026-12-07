# See LICENSE for license details.
#*****************************************************************************
# ld.S
#-----------------------------------------------------------------------------
# Test ld instruction.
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
#-------------------------------------------------------------
# Basic tests
#-------------------------------------------------------------
test_2: li gp, 2
  li x15, 0x00ff00ff00ff00ff
  la x2, tdat
  ld x14, 0(x2)
  li x7, 0x00ff00ff00ff00ff
  bne x14, x7, fail
test_3: li gp, 3
  li x15, 0xff00ff00ff00ff00
  la x2, tdat
  ld x14, 8(x2)
  li x7, 0xff00ff00ff00ff00
  bne x14, x7, fail
test_4: li gp, 4
  li x15, 0x0ff00ff00ff00ff0
  la x2, tdat
  ld x14, 16(x2)
  li x7, 0x0ff00ff00ff00ff0
  bne x14, x7, fail
test_5: li gp, 5
  li x15, 0xf00ff00ff00ff00f
  la x2, tdat
  ld x14, 24(x2)
  li x7, 0xf00ff00ff00ff00f
  bne x14, x7, fail
# Test with negative offset
test_6: li gp, 6
  li x15, 0x00ff00ff00ff00ff
  la x2, tdat4
  ld x14, -24(x2)
  li x7, 0x00ff00ff00ff00ff
  bne x14, x7, fail
test_7: li gp, 7
  li x15, 0xff00ff00ff00ff00
  la x2, tdat4
  ld x14, -16(x2)
  li x7, 0xff00ff00ff00ff00
  bne x14, x7, fail
test_8: li gp, 8
  li x15, 0x0ff00ff00ff00ff0
  la x2, tdat4
  ld x14, -8(x2)
  li x7, 0x0ff00ff00ff00ff0
  bne x14, x7, fail
test_9: li gp, 9
  li x15, 0xf00ff00ff00ff00f
  la x2, tdat4
  ld x14, 0(x2)
  li x7, 0xf00ff00ff00ff00f
  bne x14, x7, fail
# Test with a negative base
test_10: li gp, 10
  la x1, tdat
  addi x1, x1, -32
  ld x5, 32(x1)
  li x7, 0x00ff00ff00ff00ff
  bne x5, x7, fail
# Test with unaligned base
test_11: li gp, 11
  la x1, tdat
  addi x1, x1, -3
  ld x5, 11(x1)
  li x7, 0xff00ff00ff00ff00
  bne x5, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_12: li gp, 12
  li x4, 0
_L1_0: la x13, tdat2
  ld x14, 8(x13)
  addi x6, x14, 0
  li x7, 0x0ff00ff00ff00ff0
  bne x6, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
test_13: li gp, 13
  li x4, 0
_L1_1: la x13, tdat3
  ld x14, 8(x13)
  nop
  addi x6, x14, 0
  li x7, 0xf00ff00ff00ff00f
  bne x6, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
test_14: li gp, 14
  li x4, 0
_L1_2: la x13, tdat1
  ld x14, 8(x13)
  nop
  nop
  addi x6, x14, 0
  li x7, 0xff00ff00ff00ff00
  bne x6, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
test_15: li gp, 15
  li x4, 0
_L1_3: la x13, tdat2
  ld x14, 8(x13)
  li x7, 0x0ff00ff00ff00ff0
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
test_16: li gp, 16
  li x4, 0
_L1_4: la x13, tdat3
  nop
  ld x14, 8(x13)
  li x7, 0xf00ff00ff00ff00f
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
test_17: li gp, 17
  li x4, 0
_L1_5: la x13, tdat1
  nop
  nop
  ld x14, 8(x13)
  li x7, 0xff00ff00ff00ff00
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
#-------------------------------------------------------------
# Test write-after-write hazard
#-------------------------------------------------------------
test_18: li gp, 18
  la x5, tdat
  ld x2, 0(x5)
  li x2, 2
  li x7, 2
  bne x2, x7, fail
test_19: li gp, 19
  la x5, tdat
  ld x2, 0(x5)
  nop
  li x2, 2
  li x7, 2
  bne x2, x7, fail
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data

tdat:
tdat1: .dword 0x00ff00ff00ff00ff
tdat2: .dword 0xff00ff00ff00ff00
tdat3: .dword 0x0ff00ff00ff00ff0
tdat4: .dword 0xf00ff00ff00ff00f
