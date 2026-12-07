# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fcvt.S
#-----------------------------------------------------------------------------
# Test fcvt.d.{wu|w|lu|l}, fcvt.s.d, and fcvt.d.s instructions.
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
# Replace the function with the 32-bit variant defined in test_macros.h
#-------------------------------------------------------------
# Arithmetic tests
#-------------------------------------------------------------
test_2: li gp, 2
  la a0, test_2_data
  lw a3, 0(a0)
  lw a4, 4(a0)
  li a1, 2
  fcvt.d.w f10, a1
  fsd f10, 0(a0)
  lw a1, 4(a0)
  lw a0, 0(a0)
  fsflags x0
  bne a0, a3, fail
  bne a1, a4, fail
.data
  .align 3
test_2_data: .double 2.0
.text
test_3: li gp, 3
  la a0, test_3_data
  lw a3, 0(a0)
  lw a4, 4(a0)
  li a1, -2
  fcvt.d.w f10, a1
  fsd f10, 0(a0)
  lw a1, 4(a0)
  lw a0, 0(a0)
  fsflags x0
  bne a0, a3, fail
  bne a1, a4, fail
.data
  .align 3
test_3_data: .double -2.0
.text
test_4: li gp, 4
  la a0, test_4_data
  lw a3, 0(a0)
  lw a4, 4(a0)
  li a1, 2
  fcvt.d.wu f10, a1
  fsd f10, 0(a0)
  lw a1, 4(a0)
  lw a0, 0(a0)
  fsflags x0
  bne a0, a3, fail
  bne a1, a4, fail
.data
  .align 3
test_4_data: .double 2.0
.text
test_5: li gp, 5
  la a0, test_5_data
  lw a3, 0(a0)
  lw a4, 4(a0)
  li a1, -2
  fcvt.d.wu f10, a1
  fsd f10, 0(a0)
  lw a1, 4(a0)
  lw a0, 0(a0)
  fsflags x0
  bne a0, a3, fail
  bne a1, a4, fail
.data
  .align 3
test_5_data: .double 4294967294
.text
test_10: li gp, 10
  la a0, test_10_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.s.d f13, f10
  fcvt.d.s f13, f13
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_10_data: .double -1.5
  .double 0
  .double 0
  .double -1.5
.text
test_11: li gp, 11
  la a0, test_11_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.d.s f13, f10
  fcvt.s.d f13, f13
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_11_data: .float -1.5
  .float 0
  .float 0
  .float -1.5
.text
test_12: la a1, test_data_22
  fld f2, 0(a1)
  fcvt.s.d f2, f2
  fcvt.d.s f2, f2
  fsd f2, 0(a1)
  lw a0, 0(a1)
  lw a1, 4(a1)
  la x15, test_12_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 12
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_12_data: .dword 0x7ff8000000000000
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

test_data_22:
  .dword 0x7ffcffffffff8004
