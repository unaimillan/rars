# See LICENSE for license details.
#*****************************************************************************
# xor.S
#-----------------------------------------------------------------------------
# Test xor instruction.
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
# Logical tests
#-------------------------------------------------------------
test_2: li gp, 2
  li x11, 0x00000000ff00ff00
  li x12, 0x0f0f0f0f
  xor x14, x11, x12
  li x7, 0x00000000f00ff00f
  bne x14, x7, fail
test_3: li gp, 3
  li x11, 0x0ff00ff0
  li x12, 0x00000000f0f0f0f0
  xor x14, x11, x12
  li x7, 0x00000000ff00ff00
  bne x14, x7, fail
test_4: li gp, 4
  li x11, 0x00ff00ff
  li x12, 0x0f0f0f0f
  xor x14, x11, x12
  li x7, 0x0ff00ff0
  bne x14, x7, fail
test_5: li gp, 5
  li x11, 0x00000000f00ff00f
  li x12, 0x00000000f0f0f0f0
  xor x14, x11, x12
  li x7, 0x00ff00ff
  bne x14, x7, fail
#-------------------------------------------------------------
# Source/Destination tests
#-------------------------------------------------------------
test_6: li gp, 6
  li x11, 0x00000000ff00ff00
  li x12, 0x0f0f0f0f
  xor x11, x11, x12
  li x7, 0x00000000f00ff00f
  bne x11, x7, fail
test_7: li gp, 7
  li x11, 0x00000000ff00ff00
  li x12, 0x0f0f0f0f
  xor x12, x11, x12
  li x7, 0x00000000f00ff00f
  bne x12, x7, fail
test_8: li gp, 8
  li x11, 0x00000000ff00ff00
  xor x11, x11, x11
  li x7, 0
  bne x11, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_9: li gp, 9
  li x4, 0
_L1_0: li x1, 0x00000000ff00ff00
  li x2, 0x0f0f0f0f
  xor x14, x1, x2
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
  li x7, 0x00000000f00ff00f
  bne x6, x7, fail
test_10: li gp, 10
  li x4, 0
_L1_1: li x1, 0x0ff00ff0
  li x2, 0x00000000f0f0f0f0
  xor x14, x1, x2
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
  li x7, 0x00000000ff00ff00
  bne x6, x7, fail
test_11: li gp, 11
  li x4, 0
_L1_2: li x1, 0x00ff00ff
  li x2, 0x0f0f0f0f
  xor x14, x1, x2
  nop
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
  li x7, 0x0ff00ff0
  bne x6, x7, fail
test_12: li gp, 12
  li x4, 0
_L1_3: li x1, 0x00000000ff00ff00
  li x2, 0x0f0f0f0f
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
  li x7, 0x00000000f00ff00f
  bne x14, x7, fail
test_13: li gp, 13
  li x4, 0
_L1_4: li x1, 0x0ff00ff0
  li x2, 0x00000000f0f0f0f0
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
  li x7, 0x00000000ff00ff00
  bne x14, x7, fail
test_14: li gp, 14
  li x4, 0
_L1_5: li x1, 0x00ff00ff
  li x2, 0x0f0f0f0f
  nop
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
  li x7, 0x0ff00ff0
  bne x14, x7, fail
test_15: li gp, 15
  li x4, 0
_L1_6: li x1, 0x00000000ff00ff00
  nop
  li x2, 0x0f0f0f0f
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_6
  li x7, 0x00000000f00ff00f
  bne x14, x7, fail
test_16: li gp, 16
  li x4, 0
_L1_7: li x1, 0x0ff00ff0
  nop
  li x2, 0x00000000f0f0f0f0
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_7
  li x7, 0x00000000ff00ff00
  bne x14, x7, fail
test_17: li gp, 17
  li x4, 0
_L1_8: li x1, 0x00ff00ff
  nop
  nop
  li x2, 0x0f0f0f0f
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_8
  li x7, 0x0ff00ff0
  bne x14, x7, fail
test_18: li gp, 18
  li x4, 0
_L1_9: li x2, 0x0f0f0f0f
  li x1, 0x00000000ff00ff00
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_9
  li x7, 0x00000000f00ff00f
  bne x14, x7, fail
test_19: li gp, 19
  li x4, 0
_L1_10: li x2, 0x00000000f0f0f0f0
  li x1, 0x0ff00ff0
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_10
  li x7, 0x00000000ff00ff00
  bne x14, x7, fail
test_20: li gp, 20
  li x4, 0
_L1_11: li x2, 0x0f0f0f0f
  li x1, 0x00ff00ff
  nop
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_11
  li x7, 0x0ff00ff0
  bne x14, x7, fail
test_21: li gp, 21
  li x4, 0
_L1_12: li x2, 0x0f0f0f0f
  nop
  li x1, 0x00000000ff00ff00
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_12
  li x7, 0x00000000f00ff00f
  bne x14, x7, fail
test_22: li gp, 22
  li x4, 0
_L1_13: li x2, 0x00000000f0f0f0f0
  nop
  li x1, 0x0ff00ff0
  nop
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_13
  li x7, 0x00000000ff00ff00
  bne x14, x7, fail
test_23: li gp, 23
  li x4, 0
_L1_14: li x2, 0x0f0f0f0f
  nop
  nop
  li x1, 0x00ff00ff
  xor x14, x1, x2
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_14
  li x7, 0x0ff00ff0
  bne x14, x7, fail
test_24: li gp, 24
  li x1, 0x00000000ff00ff00
  xor x2, x0, x1
  li x7, 0x00000000ff00ff00
  bne x2, x7, fail
test_25: li gp, 25
  li x1, 0x00ff00ff
  xor x2, x1, x0
  li x7, 0x00ff00ff
  bne x2, x7, fail
test_26: li gp, 26
  xor x1, x0, x0
  li x7, 0
  bne x1, x7, fail
test_27: li gp, 27
  li x1, 0x11111111
  li x2, 0x22222222
  xor x0, x1, x2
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
