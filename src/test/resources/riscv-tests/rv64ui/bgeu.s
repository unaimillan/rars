# See LICENSE for license details.
#*****************************************************************************
# bgeu.S
#-----------------------------------------------------------------------------
# Test bgeu instruction.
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
# Branch tests
#-------------------------------------------------------------
# Each test checks both forward and backward branches
test_2: li gp, 2
  li x1, 0
  li x2, 0
  bgeu x1, x2, _L2_0
  bne x0, gp, fail
_L1_0: bne x0, gp, _L3_0
_L2_0: bgeu x1, x2, _L1_0
  bne x0, gp, fail
_L3_0:
test_3: li gp, 3
  li x1, 1
  li x2, 1
  bgeu x1, x2, _L2_1
  bne x0, gp, fail
_L1_1: bne x0, gp, _L3_1
_L2_1: bgeu x1, x2, _L1_1
  bne x0, gp, fail
_L3_1:
test_4: li gp, 4
  li x1, 0x00000000ffffffff
  li x2, 0x00000000ffffffff
  bgeu x1, x2, _L2_2
  bne x0, gp, fail
_L1_2: bne x0, gp, _L3_2
_L2_2: bgeu x1, x2, _L1_2
  bne x0, gp, fail
_L3_2:
test_5: li gp, 5
  li x1, 1
  li x2, 0
  bgeu x1, x2, _L2_3
  bne x0, gp, fail
_L1_3: bne x0, gp, _L3_3
_L2_3: bgeu x1, x2, _L1_3
  bne x0, gp, fail
_L3_3:
test_6: li gp, 6
  li x1, 0x00000000ffffffff
  li x2, 0x00000000fffffffe
  bgeu x1, x2, _L2_4
  bne x0, gp, fail
_L1_4: bne x0, gp, _L3_4
_L2_4: bgeu x1, x2, _L1_4
  bne x0, gp, fail
_L3_4:
test_7: li gp, 7
  li x1, 0x00000000ffffffff
  li x2, 0
  bgeu x1, x2, _L2_5
  bne x0, gp, fail
_L1_5: bne x0, gp, _L3_5
_L2_5: bgeu x1, x2, _L1_5
  bne x0, gp, fail
_L3_5:
test_8: li gp, 8
  li x1, 0
  li x2, 1
  bgeu x1, x2, _L1_6
  bne x0, gp, _L2_6
_L1_6: bne x0, gp, fail
_L2_6: bgeu x1, x2, _L1_6
_L3_6:
test_9: li gp, 9
  li x1, 0x00000000fffffffe
  li x2, 0x00000000ffffffff
  bgeu x1, x2, _L1_7
  bne x0, gp, _L2_7
_L1_7: bne x0, gp, fail
_L2_7: bgeu x1, x2, _L1_7
_L3_7:
test_10: li gp, 10
  li x1, 0
  li x2, 0x00000000ffffffff
  bgeu x1, x2, _L1_8
  bne x0, gp, _L2_8
_L1_8: bne x0, gp, fail
_L2_8: bgeu x1, x2, _L1_8
_L3_8:
test_11: li gp, 11
  li x1, 0x7fffffff
  li x2, 0x0000000080000000
  bgeu x1, x2, _L1_9
  bne x0, gp, _L2_9
_L1_9: bne x0, gp, fail
_L2_9: bgeu x1, x2, _L1_9
_L3_9:
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_12: li gp, 12
  li x4, 0
_L1_10: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_10
test_13: li gp, 13
  li x4, 0
_L1_11: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_11
test_14: li gp, 14
  li x4, 0
_L1_12: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  nop
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_12
test_15: li gp, 15
  li x4, 0
_L1_13: li x1, 0x00000000efffffff
  nop
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_13
test_16: li gp, 16
  li x4, 0
_L1_14: li x1, 0x00000000efffffff
  nop
  li x2, 0x00000000f0000000
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_14
test_17: li gp, 17
  li x4, 0
_L1_15: li x1, 0x00000000efffffff
  nop
  nop
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_15
test_18: li gp, 18
  li x4, 0
_L1_16: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_16
test_19: li gp, 19
  li x4, 0
_L1_17: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_17
test_20: li gp, 20
  li x4, 0
_L1_18: li x1, 0x00000000efffffff
  li x2, 0x00000000f0000000
  nop
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_18
test_21: li gp, 21
  li x4, 0
_L1_19: li x1, 0x00000000efffffff
  nop
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_19
test_22: li gp, 22
  li x4, 0
_L1_20: li x1, 0x00000000efffffff
  nop
  li x2, 0x00000000f0000000
  nop
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_20
test_23: li gp, 23
  li x4, 0
_L1_21: li x1, 0x00000000efffffff
  nop
  nop
  li x2, 0x00000000f0000000
  bgeu x1, x2, fail
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_21
#-------------------------------------------------------------
# Test delay slot instructions not executed nor bypassed
#-------------------------------------------------------------
test_24: li gp, 24
  li x1, 1
  bgeu x1, x0, _L1_22
  addi x1, x1, 1
  addi x1, x1, 1
  addi x1, x1, 1
  addi x1, x1, 1
_L1_22: addi x1, x1, 1
  addi x1, x1, 1
  li x7, 3
  bne x1, x7, fail
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data
