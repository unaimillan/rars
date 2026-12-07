# See LICENSE for license details.
#*****************************************************************************
# sw.S
#-----------------------------------------------------------------------------
# Test sw instruction.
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
  li x1, 0x00aa00aa
  la x15, _L7_0
  sw x1, 0(x2)
  lw x14, 0(x2)
  j _L8_0
_L7_0: mv x14, x1
_L8_0:
  li x7, 0x00aa00aa
  bne x14, x7, fail
test_3: li gp, 3
  la x2, tdat
  li x1, 0xffffffffaa00aa00
  la x15, _L7_1
  sw x1, 4(x2)
  lw x14, 4(x2)
  j _L8_1
_L7_1: mv x14, x1
_L8_1:
  li x7, 0xffffffffaa00aa00
  bne x14, x7, fail
test_4: li gp, 4
  la x2, tdat
  li x1, 0x0aa00aa0
  la x15, _L7_2
  sw x1, 8(x2)
  lw x14, 8(x2)
  j _L8_2
_L7_2: mv x14, x1
_L8_2:
  li x7, 0x0aa00aa0
  bne x14, x7, fail
test_5: li gp, 5
  la x2, tdat
  li x1, 0xffffffffa00aa00a
  la x15, _L7_3
  sw x1, 12(x2)
  lw x14, 12(x2)
  j _L8_3
_L7_3: mv x14, x1
_L8_3:
  li x7, 0xffffffffa00aa00a
  bne x14, x7, fail
# Test with negative offset
test_6: li gp, 6
  la x2, tdat8
  li x1, 0x00aa00aa
  la x15, _L7_4
  sw x1, -12(x2)
  lw x14, -12(x2)
  j _L8_4
_L7_4: mv x14, x1
_L8_4:
  li x7, 0x00aa00aa
  bne x14, x7, fail
test_7: li gp, 7
  la x2, tdat8
  li x1, 0xffffffffaa00aa00
  la x15, _L7_5
  sw x1, -8(x2)
  lw x14, -8(x2)
  j _L8_5
_L7_5: mv x14, x1
_L8_5:
  li x7, 0xffffffffaa00aa00
  bne x14, x7, fail
test_8: li gp, 8
  la x2, tdat8
  li x1, 0x0aa00aa0
  la x15, _L7_6
  sw x1, -4(x2)
  lw x14, -4(x2)
  j _L8_6
_L7_6: mv x14, x1
_L8_6:
  li x7, 0x0aa00aa0
  bne x14, x7, fail
test_9: li gp, 9
  la x2, tdat8
  li x1, 0xffffffffa00aa00a
  la x15, _L7_7
  sw x1, 0(x2)
  lw x14, 0(x2)
  j _L8_7
_L7_7: mv x14, x1
_L8_7:
  li x7, 0xffffffffa00aa00a
  bne x14, x7, fail
# Test with a negative base
test_10: li gp, 10
  la x1, tdat9
  li x2, 0x12345678
  addi x4, x1, -32
  sw x2, 32(x4)
  lw x5, 0(x1)
  li x7, 0x12345678
  bne x5, x7, fail
# Test with unaligned base
test_11: li gp, 11
  la x1, tdat9
  li x2, 0x58213098
  addi x1, x1, -3
  sw x2, 7(x1)
  la x4, tdat10
  lw x5, 0(x4)
  li x7, 0x58213098
  bne x5, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_12: li gp, 12
  li x4, 0
_L1_0: li x13, 0xffffffffaabbccdd
  la x12, tdat
  sw x13, 0(x12)
  lw x14, 0(x12)
  li x7, 0xffffffffaabbccdd
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
test_13: li gp, 13
  li x4, 0
_L1_1: li x13, 0xffffffffdaabbccd
  la x12, tdat
  nop
  sw x13, 4(x12)
  lw x14, 4(x12)
  li x7, 0xffffffffdaabbccd
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
test_14: li gp, 14
  li x4, 0
_L1_2: li x13, 0xffffffffddaabbcc
  la x12, tdat
  nop
  nop
  sw x13, 8(x12)
  lw x14, 8(x12)
  li x7, 0xffffffffddaabbcc
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
test_15: li gp, 15
  li x4, 0
_L1_3: li x13, 0xffffffffcddaabbc
  nop
  la x12, tdat
  sw x13, 12(x12)
  lw x14, 12(x12)
  li x7, 0xffffffffcddaabbc
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
test_16: li gp, 16
  li x4, 0
_L1_4: li x13, 0xffffffffccddaabb
  nop
  la x12, tdat
  nop
  sw x13, 16(x12)
  lw x14, 16(x12)
  li x7, 0xffffffffccddaabb
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
test_17: li gp, 17
  li x4, 0
_L1_5: li x13, 0xffffffffbccddaab
  nop
  nop
  la x12, tdat
  sw x13, 20(x12)
  lw x14, 20(x12)
  li x7, 0xffffffffbccddaab
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
test_18: li gp, 18
  li x4, 0
_L1_6: la x2, tdat
  li x1, 0x00112233
  sw x1, 0(x2)
  lw x14, 0(x2)
  li x7, 0x00112233
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_6
test_19: li gp, 19
  li x4, 0
_L1_7: la x2, tdat
  li x1, 0x30011223
  nop
  sw x1, 4(x2)
  lw x14, 4(x2)
  li x7, 0x30011223
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_7
test_20: li gp, 20
  li x4, 0
_L1_8: la x2, tdat
  li x1, 0x33001122
  nop
  nop
  sw x1, 8(x2)
  lw x14, 8(x2)
  li x7, 0x33001122
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_8
test_21: li gp, 21
  li x4, 0
_L1_9: la x2, tdat
  nop
  li x1, 0x23300112
  sw x1, 12(x2)
  lw x14, 12(x2)
  li x7, 0x23300112
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_9
test_22: li gp, 22
  li x4, 0
_L1_10: la x2, tdat
  nop
  li x1, 0x22330011
  nop
  sw x1, 16(x2)
  lw x14, 16(x2)
  li x7, 0x22330011
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_10
test_23: li gp, 23
  li x4, 0
_L1_11: la x2, tdat
  nop
  nop
  li x1, 0x12233001
  sw x1, 20(x2)
  lw x14, 20(x2)
  li x7, 0x12233001
  bne x14, x7, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_11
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
tdat1: .word 0xdeadbeef
tdat2: .word 0xdeadbeef
tdat3: .word 0xdeadbeef
tdat4: .word 0xdeadbeef
tdat5: .word 0xdeadbeef
tdat6: .word 0xdeadbeef
tdat7: .word 0xdeadbeef
tdat8: .word 0xdeadbeef
tdat9: .word 0xdeadbeef
tdat10: .word 0xdeadbeef
