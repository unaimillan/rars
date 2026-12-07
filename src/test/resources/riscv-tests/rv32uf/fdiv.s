# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fdiv.S
#-----------------------------------------------------------------------------
# Test f{div|sqrt}.s instructions.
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
  fdiv.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_2_data: .float 3.14159265
  .float 2.71828182
  .float 0
  .float 1.1557273520668288
.text
test_3: li gp, 3
  la a0, test_3_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fdiv.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_3_data: .float -1234
  .float 1235.1
  .float 0
  .float -0.9991093838555584
.text
test_4: li gp, 4
  la a0, test_4_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fdiv.s f13, f10, f11
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_4_data: .float 3.14159265
  .float 1.0
  .float 0
  .float 3.14159265
.text
test_5: li gp, 5
  la a0, test_5_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fsqrt.s f13, f10
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_5_data: .float 3.14159265
  .float 0
  .float 0
  .float 1.7724538498928541
.text
test_6: li gp, 6
  la a0, test_6_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fsqrt.s f13, f10
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 0
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_6_data: .float 10000
  .float 0
  .float 0
  .float 100
.text
test_7: li gp, 7
  la a0, test_7_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fsqrt.s f13, f10
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 16
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_7_data: .float -1.0
  .float 0
  .float 0
  .dword 0x000000007fc00000
.text
test_8: li gp, 8
  la a0, test_8_data
  flw f10, 0(a0)
  flw f11, 4(a0)
  flw f12, 8(a0)
  lw a3, 12(a0)
  fsqrt.s f13, f10
  fmv.x.s a0, f13
  fsflags a1, x0
  li a2, 1
  bne a0, a3, fail
  bne a1, a2, fail
.data
  .align 2
test_8_data: .float 171.0
  .float 0
  .float 0
  .float 13.076696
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
