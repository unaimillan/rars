# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fmin.S
#-----------------------------------------------------------------------------
# Test f{min|max}.d instructinos.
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
  fmin.d f13, f10, f11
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
test_2_data: .double 2.5
  .double 1.0
  .double 0
  .double 1.0
.text
test_3: li gp, 3
  la a0, test_3_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_3_data: .double -1235.1
  .double 1.1
  .double 0
  .double -1235.1
.text
test_4: li gp, 4
  la a0, test_4_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_4_data: .double 1.1
  .double -1235.1
  .double 0
  .double -1235.1
.text
test_5: li gp, 5
  la a0, test_5_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_5_data: .double NaN
  .double -1235.1
  .double 0
  .double -1235.1
.text
test_6: li gp, 6
  la a0, test_6_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_6_data: .double 3.14159265
  .double 0.00000001
  .double 0
  .double 0.00000001
.text
test_7: li gp, 7
  la a0, test_7_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_7_data: .double -1.0
  .double -2.0
  .double 0
  .double -2.0
.text
test_12: li gp, 12
  la a0, test_12_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_12_data: .double 2.5
  .double 1.0
  .double 0
  .double 2.5
.text
test_13: li gp, 13
  la a0, test_13_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_13_data: .double -1235.1
  .double 1.1
  .double 0
  .double 1.1
.text
test_14: li gp, 14
  la a0, test_14_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_14_data: .double 1.1
  .double -1235.1
  .double 0
  .double 1.1
.text
test_15: li gp, 15
  la a0, test_15_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_15_data: .double NaN
  .double -1235.1
  .double 0
  .double -1235.1
.text
test_16: li gp, 16
  la a0, test_16_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_16_data: .double 3.14159265
  .double 0.00000001
  .double 0
  .double 3.14159265
.text
test_17: li gp, 17
  la a0, test_17_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_17_data: .double -1.0
  .double -2.0
  .double 0
  .double -1.0
.text
# FMAX(sNaN, x) = x
test_20: li gp, 20
  la a0, test_20_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_20_data: .dword 0x7ff0000000000001
  .dword 0x3ff0000000000000
  .double 0
  .dword 0x3ff0000000000000
.text
# FMAX(qNaN, qNaN) = canonical NaN
test_21: li gp, 21
  la a0, test_21_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_21_data: .dword 0x7fffffffffffffff
  .dword 0x7fffffffffffffff
  .double 0
  .dword 0x7ff8000000000000
.text
# -0.0 < +0.0
test_30: li gp, 30
  la a0, test_30_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_30_data: .double -0.0
  .double 0.0
  .double 0
  .double -0.0
.text
test_31: li gp, 31
  la a0, test_31_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmin.d f13, f10, f11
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
test_31_data: .double 0.0
  .double -0.0
  .double 0
  .double -0.0
.text
test_32: li gp, 32
  la a0, test_32_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_32_data: .double -0.0
  .double 0.0
  .double 0
  .double 0.0
.text
test_33: li gp, 33
  la a0, test_33_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fmax.d f13, f10, f11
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
test_33_data: .double 0.0
  .double -0.0
  .double 0
  .double 0.0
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
