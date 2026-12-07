# See LICENSE for license details.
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
# See LICENSE for license details.
#*****************************************************************************
# fcvt_w.S
#-----------------------------------------------------------------------------
# Test fcvt{wu|w|lu|l}.d instructions.

.text
.globl main
main:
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
  fcvt.w.d a0, f10, rtz
  li t2, -1
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_2_data: .double -1.1
  .double 0
  .double 0
  .dword -1
.text
test_3: li gp, 3
  la a0, test_3_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, -1
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_3_data: .double -1.0
  .double 0
  .double 0
  .dword -1
.text
test_4: li gp, 4
  la a0, test_4_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_4_data: .double -0.9
  .double 0
  .double 0
  .dword 0
.text
test_5: li gp, 5
  la a0, test_5_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_5_data: .double 0.9
  .double 0
  .double 0
  .dword 0
.text
test_6: li gp, 6
  la a0, test_6_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_6_data: .double 1.0
  .double 0
  .double 0
  .dword 1
.text
test_7: li gp, 7
  la a0, test_7_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_7_data: .double 1.1
  .double 0
  .double 0
  .dword 1
.text
test_8: li gp, 8
  la a0, test_8_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, -1
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_8_data: .double -3e9
  .double 0
  .double 0
  .dword 0xffffffff80000000
.text
test_9: li gp, 9
  la a0, test_9_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.w.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_9_data: .double 3e9
  .double 0
  .double 0
  .dword 0x000000007fffffff
.text
test_12: li gp, 12
  la a0, test_12_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_12_data: .double -3.0
  .double 0
  .double 0
  .dword 0
.text
test_13: li gp, 13
  la a0, test_13_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_13_data: .double -1.0
  .double 0
  .double 0
  .dword 0
.text
test_14: li gp, 14
  la a0, test_14_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_14_data: .double -0.9
  .double 0
  .double 0
  .dword 0
.text
test_15: li gp, 15
  la a0, test_15_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_15_data: .double 0.9
  .double 0
  .double 0
  .dword 0
.text
test_16: li gp, 16
  la a0, test_16_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_16_data: .double 1.0
  .double 0
  .double 0
  .dword 1
.text
test_17: li gp, 17
  la a0, test_17_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_17_data: .double 1.1
  .double 0
  .double 0
  .dword 1
.text
test_18: li gp, 18
  la a0, test_18_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, 0
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_18_data: .double -3e9
  .double 0
  .double 0
  .dword 0
.text
test_19: li gp, 19
  la a0, test_19_data
  fld f10, 0(a0)
  fld f11, 8(a0)
  fld f12, 16(a0)
  lw a3, 24(a0)
  lw t1, 28(a0)
  fcvt.wu.d a0, f10, rtz
  li t2, -1
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne t1, t2, fail
  bne a1, a2, fail
.data
  .align 3
test_19_data: .double 3e9
  .double 0
  .double 0
  .dword 0xffffffffb2d05e00
.text
# test negative NaN, negative infinity conversion
test_42: li gp, 42
  la x1, tdat_d
  fld f1, 0(x1)
  fcvt.w.d x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
test_44: li gp, 44
  la x1, tdat_d
  fld f1, 16(x1)
  fcvt.w.d x1, f1
  li x7, 0x80000000
  bne x1, x7, fail
# test positive NaN, positive infinity conversion
test_52: li gp, 52
  la x1, tdat_d
  fld f1, 8(x1)
  fcvt.w.d x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
test_54: li gp, 54
  la x1, tdat_d
  fld f1, 24(x1)
  fcvt.w.d x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
# test NaN, infinity conversions to unsigned integer
test_62: li gp, 62
  la x1, tdat_d
  fld f1, 0(x1)
  fcvt.wu.d x1, f1
  li x7, -1
  bne x1, x7, fail
test_63: li gp, 63
  la x1, tdat_d
  fld f1, 8(x1)
  fcvt.wu.d x1, f1
  li x7, -1
  bne x1, x7, fail
test_64: li gp, 64
  la x1, tdat_d
  fld f1, 16(x1)
  fcvt.wu.d x1, f1
  li x7, 0
  bne x1, x7, fail
test_65: li gp, 65
  la x1, tdat_d
  fld f1, 24(x1)
  fcvt.wu.d x1, f1
  li x7, -1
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

# -NaN, NaN, -inf, +inf
tdat:
  .word 0xffffffff
  .word 0x7fffffff
  .word 0xff800000
  .word 0x7f800000
tdat_d:
  .dword 0xffffffffffffffff
  .dword 0x7fffffffffffffff
  .dword 0xfff0000000000000
  .dword 0x7ff0000000000000
