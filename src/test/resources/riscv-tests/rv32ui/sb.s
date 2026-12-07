# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# sb.S
#-----------------------------------------------------------------------------
# Test sb instruction.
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
  la x2, tdat
  li x1, -86
  la x15, _L7_0
  sb x1, 0(x2)
  lb x14, 0(x2)
  j _L8_0
_L7_0: mv x14, x1
_L8_0:
  li x7, -86
  bne x14, x7, fail
test_3: li gp, 3
  la x2, tdat
  li x1, 0
  la x15, _L7_1
  sb x1, 1(x2)
  lb x14, 1(x2)
  j _L8_1
_L7_1: mv x14, x1
_L8_1:
  li x7, 0
  bne x14, x7, fail
test_4: li gp, 4
  la x2, tdat
  li x1, 0xffffefa0
  la x15, _L7_2
  sb x1, 2(x2)
  lh x14, 2(x2)
  j _L8_2
_L7_2: mv x14, x1
_L8_2:
  li x7, 0xffffefa0
  bne x14, x7, fail
test_5: li gp, 5
  la x2, tdat
  li x1, 10
  la x15, _L7_3
  sb x1, 3(x2)
  lb x14, 3(x2)
  j _L8_3
_L7_3: mv x14, x1
_L8_3:
  li x7, 10
  bne x14, x7, fail
# Test with negative offset
test_6: li gp, 6
  la x2, tdat8
  li x1, -86
  la x15, _L7_4
  sb x1, -3(x2)
  lb x14, -3(x2)
  j _L8_4
_L7_4: mv x14, x1
_L8_4:
  li x7, -86
  bne x14, x7, fail
test_7: li gp, 7
  la x2, tdat8
  li x1, 0
  la x15, _L7_5
  sb x1, -2(x2)
  lb x14, -2(x2)
  j _L8_5
_L7_5: mv x14, x1
_L8_5:
  li x7, 0
  bne x14, x7, fail
test_8: li gp, 8
  la x2, tdat8
  li x1, -96
  la x15, _L7_6
  sb x1, -1(x2)
  lb x14, -1(x2)
  j _L8_6
_L7_6: mv x14, x1
_L8_6:
  li x7, -96
  bne x14, x7, fail
test_9: li gp, 9
  la x2, tdat8
  li x1, 10
  la x15, _L7_7
  sb x1, 0(x2)
  lb x14, 0(x2)
  j _L8_7
_L7_7: mv x14, x1
_L8_7:
  li x7, 10
  bne x14, x7, fail
# Test with a negative base
test_10: li gp, 10
  la x1, tdat9
  li x2, 0x12345678
  addi x4, x1, -32
  sb x2, 32(x4)
  lb x5, 0(x1)
  li x7, 120
  bne x5, x7, fail
# Test with unaligned base
test_11: li gp, 11
  la x1, tdat9
  li x2, 0x00003098
  addi x1, x1, -6
  sb x2, 7(x1)
  la x4, tdat10
  lb x5, 0(x4)
  li x7, -104
  bne x5, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_12: li gp, 12
  li x4, 0
_L1_0: li x13, -35
  la x12, tdat
  sb x13, 0(x12)
  lb x14, 0(x12)
  li x7, -35
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
test_13: li gp, 13
  li x4, 0
_L1_1: li x13, -51
  la x12, tdat
  nop
  sb x13, 1(x12)
  lb x14, 1(x12)
  li x7, -51
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
test_14: li gp, 14
  li x4, 0
_L1_2: li x13, -52
  la x12, tdat
  nop
  nop
  sb x13, 2(x12)
  lb x14, 2(x12)
  li x7, -52
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
test_15: li gp, 15
  li x4, 0
_L1_3: li x13, -68
  nop
  la x12, tdat
  sb x13, 3(x12)
  lb x14, 3(x12)
  li x7, -68
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
test_16: li gp, 16
  li x4, 0
_L1_4: li x13, -69
  nop
  la x12, tdat
  nop
  sb x13, 4(x12)
  lb x14, 4(x12)
  li x7, -69
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
test_17: li gp, 17
  li x4, 0
_L1_5: li x13, -85
  nop
  nop
  la x12, tdat
  sb x13, 5(x12)
  lb x14, 5(x12)
  li x7, -85
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
test_18: li gp, 18
  li x4, 0
_L1_6: la x2, tdat
  li x1, 51
  sb x1, 0(x2)
  lb x14, 0(x2)
  li x7, 51
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_6
test_19: li gp, 19
  li x4, 0
_L1_7: la x2, tdat
  li x1, 35
  nop
  sb x1, 1(x2)
  lb x14, 1(x2)
  li x7, 35
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_7
test_20: li gp, 20
  li x4, 0
_L1_8: la x2, tdat
  li x1, 34
  nop
  nop
  sb x1, 2(x2)
  lb x14, 2(x2)
  li x7, 34
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_8
test_21: li gp, 21
  li x4, 0
_L1_9: la x2, tdat
  nop
  li x1, 18
  sb x1, 3(x2)
  lb x14, 3(x2)
  li x7, 18
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_9
test_22: li gp, 22
  li x4, 0
_L1_10: la x2, tdat
  nop
  li x1, 17
  nop
  sb x1, 4(x2)
  lb x14, 4(x2)
  li x7, 17
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_10
test_23: li gp, 23
  li x4, 0
_L1_11: la x2, tdat
  nop
  nop
  li x1, 1
  sb x1, 5(x2)
  lb x14, 5(x2)
  li x7, 1
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_11
  li a0, 239
  la a1, tdat
  sb a0, 3(a1)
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
tdat1: .byte 0x000000ef
tdat2: .byte 0x000000ef
tdat3: .byte 0x000000ef
tdat4: .byte 0x000000ef
tdat5: .byte 0x000000ef
tdat6: .byte 0x000000ef
tdat7: .byte 0x000000ef
tdat8: .byte 0x000000ef
tdat9: .byte 0x000000ef
tdat10: .byte 0x000000ef
