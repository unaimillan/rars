# See LICENSE for license details.
#*****************************************************************************
# slli.S
#-----------------------------------------------------------------------------
# Test slli instruction.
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
  li x13, 1
  slli x14, x13, 0
  li x7, 1
  bne x14, x7, fail
test_3: li gp, 3
  li x13, 1
  slli x14, x13, 1
  li x7, 2
  bne x14, x7, fail
test_4: li gp, 4
  li x13, 1
  slli x14, x13, 7
  li x7, 128
  bne x14, x7, fail
test_5: li gp, 5
  li x13, 1
  slli x14, x13, 14
  li x7, 0x00004000
  bne x14, x7, fail
test_6: li gp, 6
  li x13, 1
  slli x14, x13, 31
  li x7, 0x0000000080000000
  bne x14, x7, fail
test_7: li gp, 7
  li x13, -1
  slli x14, x13, 0
  li x7, -1
  bne x14, x7, fail
test_8: li gp, 8
  li x13, -1
  slli x14, x13, 1
  li x7, -2
  bne x14, x7, fail
test_9: li gp, 9
  li x13, -1
  slli x14, x13, 7
  li x7, -128
  bne x14, x7, fail
test_10: li gp, 10
  li x13, -1
  slli x14, x13, 14
  li x7, 0xffffffffffffc000
  bne x14, x7, fail
test_11: li gp, 11
  li x13, -1
  slli x14, x13, 31
  li x7, 0xffffffff80000000
  bne x14, x7, fail
test_12: li gp, 12
  li x13, 0x21212121
  slli x14, x13, 0
  li x7, 0x21212121
  bne x14, x7, fail
test_13: li gp, 13
  li x13, 0x21212121
  slli x14, x13, 1
  li x7, 0x42424242
  bne x14, x7, fail
test_14: li gp, 14
  li x13, 0x21212121
  slli x14, x13, 7
  li x7, 0x0000001090909080
  bne x14, x7, fail
test_15: li gp, 15
  li x13, 0x21212121
  slli x14, x13, 14
  li x7, 0x0000084848484000
  bne x14, x7, fail
test_16: li gp, 16
  li x13, 0x21212121
  slli x14, x13, 31
  li x7, 0x1090909080000000
  bne x14, x7, fail
test_50: li gp, 50
  li x13, 1
  slli x14, x13, 63
  li x7, 0x8000000000000000
  bne x14, x7, fail
test_51: li gp, 51
  li x13, -1
  slli x14, x13, 39
  li x7, 0xffffff8000000000
  bne x14, x7, fail
test_52: li gp, 52
  li x13, 0x21212121
  slli x14, x13, 43
  li x7, 0x0909080000000000
  bne x14, x7, fail
#-------------------------------------------------------------
# Source/Destination tests
#-------------------------------------------------------------
test_17: li gp, 17
  li x11, 1
  slli x11, x11, 7
  li x7, 128
  bne x11, x7, fail
#-------------------------------------------------------------
# Bypassing tests
#-------------------------------------------------------------
test_18: li gp, 18
  li x4, 0
_L1_0: li x1, 1
  slli x14, x1, 7
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_0
  li x7, 128
  bne x6, x7, fail
test_19: li gp, 19
  li x4, 0
_L1_1: li x1, 1
  slli x14, x1, 14
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_1
  li x7, 0x00004000
  bne x6, x7, fail
test_20: li gp, 20
  li x4, 0
_L1_2: li x1, 1
  slli x14, x1, 31
  nop
  nop
  addi x6, x14, 0
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_2
  li x7, 0x0000000080000000
  bne x6, x7, fail
test_21: li gp, 21
  li x4, 0
_L1_3: li x1, 1
  slli x14, x1, 7
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_3
  li x7, 128
  bne x14, x7, fail
test_22: li gp, 22
  li x4, 0
_L1_4: li x1, 1
  nop
  slli x14, x1, 14
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_4
  li x7, 0x00004000
  bne x14, x7, fail
test_23: li gp, 23
  li x4, 0
_L1_5: li x1, 1
  nop
  nop
  slli x14, x1, 31
  addi x4, x4, 1
  li x5, 2
  bne x4, x5, _L1_5
  li x7, 0x0000000080000000
  bne x14, x7, fail
test_24: li gp, 24
  slli x1, x0, 31
  li x7, 0
  bne x1, x7, fail
test_25: li gp, 25
  li x1, 33
  slli x0, x1, 20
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
