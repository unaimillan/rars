# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fmadd.S
#-----------------------------------------------------------------------------
# Test f[n]m{add|sub}.s and f[n]m{add|sub}.d instructions.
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
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmadd.d f13, f10, f11, f12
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
test_2_data: .double 1.0
  .double 2.5
  .double 1.0
  .double 3.5
.text
test_3: li gp, 3
  la a0, test_3_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmadd.d f13, f10, f11, f12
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
test_3_data: .double -1.0
  .double -1235.1
  .double 1.1
  .double 1236.1999999999999
.text
test_4: li gp, 4
  la a0, test_4_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmadd.d f13, f10, f11, f12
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
test_4_data: .double 2.0
  .double -5.0
  .double -2.0
  .double -12.0
.text
test_5: li gp, 5
  la a0, test_5_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmadd.d f13, f10, f11, f12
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
test_5_data: .double 1.0
  .double 2.5
  .double 1.0
  .double -3.5
.text
test_6: li gp, 6
  la a0, test_6_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmadd.d f13, f10, f11, f12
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
test_6_data: .double -1.0
  .double -1235.1
  .double 1.1
  .double -1236.1999999999999
.text
test_7: li gp, 7
  la a0, test_7_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmadd.d f13, f10, f11, f12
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
test_7_data: .double 2.0
  .double -5.0
  .double -2.0
  .double 12.0
.text
test_8: li gp, 8
  la a0, test_8_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmsub.d f13, f10, f11, f12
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
test_8_data: .double 1.0
  .double 2.5
  .double 1.0
  .double 1.5
.text
test_9: li gp, 9
  la a0, test_9_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmsub.d f13, f10, f11, f12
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
test_9_data: .double -1.0
  .double -1235.1
  .double 1.1
  .double 1234
.text
test_10: li gp, 10
  la a0, test_10_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmsub.d f13, f10, f11, f12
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
test_10_data: .double 2.0
  .double -5.0
  .double -2.0
  .double -8.0
.text
test_11: li gp, 11
  la a0, test_11_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmsub.d f13, f10, f11, f12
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
test_11_data: .double 1.0
  .double 2.5
  .double 1.0
  .double -1.5
.text
test_12: li gp, 12
  la a0, test_12_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmsub.d f13, f10, f11, f12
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
test_12_data: .double -1.0
  .double -1235.1
  .double 1.1
  .double -1234
.text
test_13: li gp, 13
  la a0, test_13_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fnmsub.d f13, f10, f11, f12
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
test_13_data: .double 2.0
  .double -5.0
  .double -2.0
  .double 8.0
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
