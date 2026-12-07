# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fdiv.S
#-----------------------------------------------------------------------------
# Test f{div|sqrt}.d instructions.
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
# Replace the functions with the 32-bit variants defined in test_macros.h
#-------------------------------------------------------------
# Arithmetic tests
#-------------------------------------------------------------
test_2: li gp, 2
  la a0, test_2_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fdiv.d f13, f10, f11
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_2_data: .double 3.14159265
  .double 2.71828182
  .double 0
  .double 1.1557273520668288
.text
test_3: li gp, 3
  la a0, test_3_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fdiv.d f13, f10, f11
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_3_data: .double -1234
  .double 1235.1
  .double 0
  .double -0.9991093838555584
.text
test_4: li gp, 4
  la a0, test_4_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fdiv.d f13, f10, f11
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
test_4_data: .double 3.14159265
  .double 1.0
  .double 0
  .double 3.14159265
.text
test_5: li gp, 5
  la a0, test_5_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fsqrt.d f13, f10
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_5_data: .double 3.14159265
  .double 0
  .double 0
  .double 1.7724538498928541
.text
test_6: li gp, 6
  la a0, test_6_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fsqrt.d f13, f10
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
test_6_data: .double 10000
  .double 0
  .double 0
  .double 100
.text
test_16: li gp, 16
  la a0, test_16_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fsqrt.d f13, f10
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_16_data: .double -1.0
  .double 0
  .double 0
  .dword 0x7ff8000000000000
.text
test_7: li gp, 7
  la a0, test_7_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fsqrt.d f13, f10
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_7_data: .double 171.0
  .double 0
  .double 0
  .double 13.076696830622021
.text
test_8: li gp, 8
  la a0, test_8_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fsqrt.d f13, f10
  fsd f13, 0(a0)
  lw t2, 4(a0)
  lw a0, 0(a0)
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_8_data: .double 1.60795e-7
  .double 0
  .double 0
  .double 0.00040099251863345283320230749702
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
