# See LICENSE for license details.
#*****************************************************************************
# fcvt_w.S
#-----------------------------------------------------------------------------
# Test fcvt{wu|w|lu|l}.s instructions.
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
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_2_data: .float -1.1
  .float 0
  .float 0
  .word -1
.text
test_3: li gp, 3
  la a0, test_3_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_3_data: .float -1.0
  .float 0
  .float 0
  .word -1
.text
test_4: li gp, 4
  la a0, test_4_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_4_data: .float -0.9
  .float 0
  .float 0
  .word 0
.text
test_5: li gp, 5
  la a0, test_5_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_5_data: .float 0.9
  .float 0
  .float 0
  .word 0
.text
test_6: li gp, 6
  la a0, test_6_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_6_data: .float 1.0
  .float 0
  .float 0
  .word 1
.text
test_7: li gp, 7
  la a0, test_7_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_7_data: .float 1.1
  .float 0
  .float 0
  .word 1
.text
test_8: li gp, 8
  la a0, test_8_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_8_data: .float -3e9
  .float 0
  .float 0
  .word 0x80000000
.text
test_9: li gp, 9
  la a0, test_9_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.w.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_9_data: .float 3e9
  .float 0
  .float 0
  .word 0x7fffffff
.text
test_12: li gp, 12
  la a0, test_12_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_12_data: .float -3.0
  .float 0
  .float 0
  .word 0
.text
test_13: li gp, 13
  la a0, test_13_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_13_data: .float -1.0
  .float 0
  .float 0
  .word 0
.text
test_14: li gp, 14
  la a0, test_14_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_14_data: .float -0.9
  .float 0
  .float 0
  .word 0
.text
test_15: li gp, 15
  la a0, test_15_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_15_data: .float 0.9
  .float 0
  .float 0
  .word 0
.text
test_16: li gp, 16
  la a0, test_16_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_16_data: .float 1.0
  .float 0
  .float 0
  .word 1
.text
test_17: li gp, 17
  la a0, test_17_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_17_data: .float 1.1
  .float 0
  .float 0
  .word 1
.text
test_18: li gp, 18
  la a0, test_18_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_18_data: .float -3e9
  .float 0
  .float 0
  .word 0
.text
test_19: li gp, 19
  la a0, test_19_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.wu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_19_data: .float 3e9
  .float 0
  .float 0
  .word 0xb2d05e00
.text
test_22: li gp, 22
  la a0, test_22_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_22_data: .float -1.1
  .float 0
  .float 0
  .word -1
.text
test_23: li gp, 23
  la a0, test_23_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_23_data: .float -1.0
  .float 0
  .float 0
  .word -1
.text
test_24: li gp, 24
  la a0, test_24_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_24_data: .float -0.9
  .float 0
  .float 0
  .word 0
.text
test_25: li gp, 25
  la a0, test_25_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_25_data: .float 0.9
  .float 0
  .float 0
  .word 0
.text
test_26: li gp, 26
  la a0, test_26_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_26_data: .float 1.0
  .float 0
  .float 0
  .word 1
.text
test_27: li gp, 27
  la a0, test_27_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.l.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_27_data: .float 1.1
  .float 0
  .float 0
  .word 1
.text
test_32: li gp, 32
  la a0, test_32_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_32_data: .float -3.0
  .float 0
  .float 0
  .word 0
.text
test_33: li gp, 33
  la a0, test_33_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_33_data: .float -1.0
  .float 0
  .float 0
  .word 0
.text
test_34: li gp, 34
  la a0, test_34_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_34_data: .float -0.9
  .float 0
  .float 0
  .word 0
.text
test_35: li gp, 35
  la a0, test_35_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_35_data: .float 0.9
  .float 0
  .float 0
  .word 0
.text
test_36: li gp, 36
  la a0, test_36_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_36_data: .float 1.0
  .float 0
  .float 0
  .word 1
.text
test_37: li gp, 37
  la a0, test_37_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_37_data: .float 1.1
  .float 0
  .float 0
  .word 1
.text
test_38: li gp, 38
  la a0, test_38_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fcvt.lu.s a0, f10, rtz
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_38_data: .float -3e9
  .float 0
  .float 0
  .word 0
.text
# test negative NaN, negative infinity conversion
test_42: li gp, 42
  la x1, tdat
  flw f1, 0(x1)
  fcvt.w.s x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
test_44: li gp, 44
  la x1, tdat
  flw f1, 8(x1)
  fcvt.w.s x1, f1
  li x7, 0xffffffff80000000
  bne x1, x7, fail
test_43: li gp, 43
  la x1, tdat
  flw f1, 0(x1)
  fcvt.l.s x1, f1
  li x7, 0x7fffffffffffffff
  bne x1, x7, fail
test_45: li gp, 45
  la x1, tdat
  flw f1, 8(x1)
  fcvt.l.s x1, f1
  li x7, 0x8000000000000000
  bne x1, x7, fail
# test positive NaN, positive infinity conversion
test_52: li gp, 52
  la x1, tdat
  flw f1, 4(x1)
  fcvt.w.s x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
test_54: li gp, 54
  la x1, tdat
  flw f1, 12(x1)
  fcvt.w.s x1, f1
  li x7, 0x7fffffff
  bne x1, x7, fail
test_53: li gp, 53
  la x1, tdat
  flw f1, 4(x1)
  fcvt.l.s x1, f1
  li x7, 0x7fffffffffffffff
  bne x1, x7, fail
test_55: li gp, 55
  la x1, tdat
  flw f1, 12(x1)
  fcvt.l.s x1, f1
  li x7, 0x7fffffffffffffff
  bne x1, x7, fail
# test NaN, infinity conversions to unsigned integer
test_62: li gp, 62
  la x1, tdat
  flw f1, 0(x1)
  fcvt.wu.s x1, f1
  li x7, -1
  bne x1, x7, fail
test_63: li gp, 63
  la x1, tdat
  flw f1, 4(x1)
  fcvt.wu.s x1, f1
  li x7, -1
  bne x1, x7, fail
test_64: li gp, 64
  la x1, tdat
  flw f1, 8(x1)
  fcvt.wu.s x1, f1
  li x7, 0
  bne x1, x7, fail
test_65: li gp, 65
  la x1, tdat
  flw f1, 12(x1)
  fcvt.wu.s x1, f1
  li x7, -1
  bne x1, x7, fail
test_66: li gp, 66
  la x1, tdat
  flw f1, 0(x1)
  fcvt.lu.s x1, f1
  li x7, -1
  bne x1, x7, fail
test_67: li gp, 67
  la x1, tdat
  flw f1, 4(x1)
  fcvt.lu.s x1, f1
  li x7, -1
  bne x1, x7, fail
test_68: li gp, 68
  la x1, tdat
  flw f1, 8(x1)
  fcvt.lu.s x1, f1
  li x7, 0
  bne x1, x7, fail
test_69: li gp, 69
  la x1, tdat
  flw f1, 12(x1)
  fcvt.lu.s x1, f1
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
