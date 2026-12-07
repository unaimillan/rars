# See LICENSE for license details.
#*****************************************************************************
# fcvt.S
#-----------------------------------------------------------------------------
# Test fcvt.s.{wu|w|lu|l}, fcvt.s.d, and fcvt.d.s instructions.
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
  la a0, test_2_data
  lw a3, 0(a0)
  li a0, 2
  fcvt.s.w f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_2_data: .float 2.0
.text
test_3: li gp, 3
  la a0, test_3_data
  lw a3, 0(a0)
  li a0, -2
  fcvt.s.w f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_3_data: .float -2.0
.text
test_4: li gp, 4
  la a0, test_4_data
  lw a3, 0(a0)
  li a0, 2
  fcvt.s.wu f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_4_data: .float 2.0
.text
test_5: li gp, 5
  la a0, test_5_data
  lw a3, 0(a0)
  li a0, -2
  fcvt.s.wu f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_5_data: .float 4.2949673e9
.text
test_6: li gp, 6
  la a0, test_6_data
  lw a3, 0(a0)
  li a0, 2
  fcvt.s.l f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_6_data: .float 2.0
.text
test_7: li gp, 7
  la a0, test_7_data
  lw a3, 0(a0)
  li a0, -2
  fcvt.s.l f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_7_data: .float -2.0
.text
test_8: li gp, 8
  la a0, test_8_data
  lw a3, 0(a0)
  li a0, 2
  fcvt.s.lu f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_8_data: .float 2.0
.text
test_9: li gp, 9
  la a0, test_9_data
  lw a3, 0(a0)
  li a0, -2
  fcvt.s.lu f10, a0
  fsflags x0
  fmv.x.s a0, f10
  bne a0, a3, fail
.data
  .align 2
test_9_data: .float 1.8446744e19
.text
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data
