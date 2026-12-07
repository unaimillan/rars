# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fmin.S
#-----------------------------------------------------------------------------
# Test f{min|max}.s instructinos.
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
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_2_data: .float 2.5
  .float 1.0
  .float 0
  .float 1.0
.text
test_3: li gp, 3
  la a0, test_3_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_3_data: .float -1235.1
  .float 1.1
  .float 0
  .float -1235.1
.text
test_4: li gp, 4
  la a0, test_4_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_4_data: .float 1.1
  .float -1235.1
  .float 0
  .float -1235.1
.text
test_5: li gp, 5
  la a0, test_5_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_5_data: .float NaN
  .float -1235.1
  .float 0
  .float -1235.1
.text
test_6: li gp, 6
  la a0, test_6_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_6_data: .float 3.14159265
  .float 0.00000001
  .float 0
  .float 0.00000001
.text
test_7: li gp, 7
  la a0, test_7_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_7_data: .float -1.0
  .float -2.0
  .float 0
  .float -2.0
.text
test_12: li gp, 12
  la a0, test_12_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_12_data: .float 2.5
  .float 1.0
  .float 0
  .float 2.5
.text
test_13: li gp, 13
  la a0, test_13_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_13_data: .float -1235.1
  .float 1.1
  .float 0
  .float 1.1
.text
test_14: li gp, 14
  la a0, test_14_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_14_data: .float 1.1
  .float -1235.1
  .float 0
  .float 1.1
.text
test_15: li gp, 15
  la a0, test_15_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_15_data: .float NaN
  .float -1235.1
  .float 0
  .float -1235.1
.text
test_16: li gp, 16
  la a0, test_16_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_16_data: .float 3.14159265
  .float 0.00000001
  .float 0
  .float 3.14159265
.text
test_17: li gp, 17
  la a0, test_17_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_17_data: .float -1.0
  .float -2.0
  .float 0
  .float -1.0
.text
# FMAX(sNaN, x) = x
test_20: li gp, 20
  la a0, test_20_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_20_data: .word 0x7f800001
  .word 0x3f800000
  .float 0
  .word 0x3f800000
.text
# FMAX(qNaN, qNaN) = canonical NaN
test_21: li gp, 21
  la a0, test_21_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_21_data: .word 0x7fffffff
  .word 0x7fffffff
  .float 0
  .word 0x7fc00000
.text
# -0.0 < +0.0
test_30: li gp, 30
  la a0, test_30_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_30_data: .float -0.0
  .float 0.0
  .float 0
  .float -0.0
.text
test_31: li gp, 31
  la a0, test_31_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmin.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_31_data: .float 0.0
  .float -0.0
  .float 0
  .float -0.0
.text
test_32: li gp, 32
  la a0, test_32_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_32_data: .float -0.0
  .float 0.0
  .float 0
  .float 0.0
.text
test_33: li gp, 33
  la a0, test_33_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fmax.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_33_data: .float 0.0
  .float -0.0
  .float 0
  .float 0.0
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
