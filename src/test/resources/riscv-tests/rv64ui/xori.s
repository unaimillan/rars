# See LICENSE for license details.
#*****************************************************************************
# xori.S
#-----------------------------------------------------------------------------
# Test xori instruction.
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
  li x13, 0x00ff0f00
  xori x14, x13, -241
  li x7, 0xffffffffff00f00f
  bne x14, x7, fail
test_3: li gp, 3
  li x13, 0x0ff00ff0
  xori x14, x13, 240
  li x7, 0x0ff00f00
  bne x14, x7, fail
test_4: li gp, 4
  li x13, 0x00ff08ff
  xori x14, x13, 1807
  li x7, 0x00ff0ff0
  bne x14, x7, fail
test_5: li gp, 5
  li x13, 0xfffffffff00ff00f
  xori x14, x13, 240
  li x7, 0xfffffffff00ff0ff
  bne x14, x7, fail
#-------------------------------------------------------------
# Source/Destination tests
#-------------------------------------------------------------
test_6: li gp, 6
  li x11, 0xffffffffff00f700
  xori x11, x11, 1807
  li x7, 0xffffffffff00f00f
  bne x11, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_7: li gp, 7
  li x4, 0
_L1_0: li x1, 0x0ff00ff0
  xori x14, x1, 240
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
  li x7, 0x0ff00f00
  bne x6, x7, fail
test_8: li gp, 8
  li x4, 0
_L1_1: li x1, 0x00ff08ff
  xori x14, x1, 1807
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
  li x7, 0x00ff0ff0
  bne x6, x7, fail
test_9: li gp, 9
  li x4, 0
_L1_2: li x1, 0xfffffffff00ff00f
  xori x14, x1, 240
  nop
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
  li x7, 0xfffffffff00ff0ff
  bne x6, x7, fail
test_10: li gp, 10
  li x4, 0
_L1_3: li x1, 0x0ff00ff0
  xori x14, x1, 240
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
  li x7, 0x0ff00f00
  bne x14, x7, fail
test_11: li gp, 11
  li x4, 0
_L1_4: li x1, 0x00ff0fff
  nop
  xori x14, x1, 15
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
  li x7, 0x00ff0ff0
  bne x14, x7, fail
test_12: li gp, 12
  li x4, 0
_L1_5: li x1, 0xfffffffff00ff00f
  nop
  nop
  xori x14, x1, 240
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
  li x7, 0xfffffffff00ff0ff
  bne x14, x7, fail
test_13: li gp, 13
  xori x1, x0, 240
  li x7, 240
  bne x1, x7, fail
test_14: li gp, 14
  li x1, 0x00ff00ff
  xori x0, x1, 1807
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
