# See LICENSE for license details.
#*****************************************************************************
# mulhsu.S
#-----------------------------------------------------------------------------
# Test mulhsu instruction.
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
# Arithmetic tests
#-------------------------------------------------------------
test_2: li gp, 2
  li x11, 0
  li x12, 0
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
test_3: li gp, 3
  li x11, 1
  li x12, 1
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
test_4: li gp, 4
  li x11, 3
  li x12, 7
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
test_5: li gp, 5
  li x11, 0
  li x12, 0xffff8000
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
test_6: li gp, 6
  li x11, 0x80000000
  li x12, 0
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
test_7: li gp, 7
  li x11, 0x80000000
  li x12, 0xffff8000
  mulhsu x14, x11, x12
  li x7, 0x80004000
  bne x14, x7, fail
test_30: li gp, 30
  li x11, 0xaaaaaaab
  li x12, 0x0002fe7d
  mulhsu x14, x11, x12
  li x7, 0xffff0081
  bne x14, x7, fail
test_31: li gp, 31
  li x11, 0x0002fe7d
  li x12, 0xaaaaaaab
  mulhsu x14, x11, x12
  li x7, 0x0001fefe
  bne x14, x7, fail
test_32: li gp, 32
  li x11, 0xff000000
  li x12, 0xff000000
  mulhsu x14, x11, x12
  li x7, 0xff010000
  bne x14, x7, fail
test_33: li gp, 33
  li x11, -1
  li x12, -1
  mulhsu x14, x11, x12
  li x7, -1
  bne x14, x7, fail
test_34: li gp, 34
  li x11, -1
  li x12, 1
  mulhsu x14, x11, x12
  li x7, -1
  bne x14, x7, fail
test_35: li gp, 35
  li x11, 1
  li x12, -1
  mulhsu x14, x11, x12
  li x7, 0
  bne x14, x7, fail
#-------------------------------------------------------------
# Source/Destination tests
#-------------------------------------------------------------
test_8: li gp, 8
  li x11, 0x00d00000
  li x12, 0x00b00000
  mulhsu x11, x11, x12
  li x7, 0x00008f00
  bne x11, x7, fail
test_9: li gp, 9
  li x11, 0x00e00000
  li x12, 0x00b00000
  mulhsu x12, x11, x12
  li x7, 0x00009a00
  bne x12, x7, fail
test_10: li gp, 10
  li x11, 0x00d00000
  mulhsu x11, x11, x11
  li x7, 0x0000a900
  bne x11, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_11: li gp, 11
  li x4, 0
_L1_0: li x1, 0x00d00000
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
  li x7, 0x00008f00
  bne x6, x7, fail
test_12: li gp, 12
  li x4, 0
_L1_1: li x1, 0x00e00000
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
  li x7, 0x00009a00
  bne x6, x7, fail
test_13: li gp, 13
  li x4, 0
_L1_2: li x1, 0x00f00000
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  nop
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
  li x7, 0x0000a500
  bne x6, x7, fail
test_14: li gp, 14
  li x4, 0
_L1_3: li x1, 0x00d00000
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
  li x7, 0x00008f00
  bne x14, x7, fail
test_15: li gp, 15
  li x4, 0
_L1_4: li x1, 0x00e00000
  li x2, 0x00b00000
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
  li x7, 0x00009a00
  bne x14, x7, fail
test_16: li gp, 16
  li x4, 0
_L1_5: li x1, 0x00f00000
  li x2, 0x00b00000
  nop
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
  li x7, 0x0000a500
  bne x14, x7, fail
test_17: li gp, 17
  li x4, 0
_L1_6: li x1, 0x00d00000
  nop
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_6
  li x7, 0x00008f00
  bne x14, x7, fail
test_18: li gp, 18
  li x4, 0
_L1_7: li x1, 0x00e00000
  nop
  li x2, 0x00b00000
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_7
  li x7, 0x00009a00
  bne x14, x7, fail
test_19: li gp, 19
  li x4, 0
_L1_8: li x1, 0x00f00000
  nop
  nop
  li x2, 0x00b00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_8
  li x7, 0x0000a500
  bne x14, x7, fail
test_20: li gp, 20
  li x4, 0
_L1_9: li x2, 0x00b00000
  li x1, 0x00d00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_9
  li x7, 0x00008f00
  bne x14, x7, fail
test_21: li gp, 21
  li x4, 0
_L1_10: li x2, 0x00b00000
  li x1, 0x00e00000
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_10
  li x7, 0x00009a00
  bne x14, x7, fail
test_22: li gp, 22
  li x4, 0
_L1_11: li x2, 0x00b00000
  li x1, 0x00f00000
  nop
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_11
  li x7, 0x0000a500
  bne x14, x7, fail
test_23: li gp, 23
  li x4, 0
_L1_12: li x2, 0x00b00000
  nop
  li x1, 0x00d00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_12
  li x7, 0x00008f00
  bne x14, x7, fail
test_24: li gp, 24
  li x4, 0
_L1_13: li x2, 0x00b00000
  nop
  li x1, 0x00e00000
  nop
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_13
  li x7, 0x00009a00
  bne x14, x7, fail
test_25: li gp, 25
  li x4, 0
_L1_14: li x2, 0x00b00000
  nop
  nop
  li x1, 0x00f00000
  mulhsu x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_14
  li x7, 0x0000a500
  bne x14, x7, fail
test_26: li gp, 26
  li x1, 0x7c000000
  mulhsu x2, x0, x1
  li x7, 0
  bne x2, x7, fail
test_27: li gp, 27
  li x1, 0x80000000
  mulhsu x2, x1, x0
  li x7, 0
  bne x2, x7, fail
test_28: li gp, 28
  mulhsu x1, x0, x0
  li x7, 0
  bne x1, x7, fail
test_29: li gp, 29
  li x1, 0x02100000
  li x2, 0x02200000
  mulhsu x0, x1, x2
  li x7, 0
  bne x0, x7, fail
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data
