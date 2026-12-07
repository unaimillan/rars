# See LICENSE for license details.
#*****************************************************************************
# ldst.S
#-----------------------------------------------------------------------------
# This test verifies that flw, fld, fsw, and fsd work properly.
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
  la s0, tdat
test_2: fld f2, 0(s0)
  fsd f2, 16(s0)
  lw a0, 16(s0)
  lw a1, 20(s0)
  la x15, test_2_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 2
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_2_data: .dword 0x40000000bf800000
.text
  sw x0, 16(s0)
test_3: fld f2, 0(s0)
  fsw f2, 16(s0)
  lw a0, 16(s0)
  lw a1, 20(s0)
  la x15, test_3_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 3
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_3_data: .dword 0x40000000bf800000
.text
  sw x0, 16(s0)
test_4: flw f2, 0(s0)
  fsw f2, 16(s0)
  lw a0, 16(s0)
  lw a1, 20(s0)
  la x15, test_4_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 4
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_4_data: .dword 0x40000000bf800000
.text
test_5: fld f2, 8(s0)
  fsd f2, 16(s0)
  lw a0, 16(s0)
  lw a1, 20(s0)
  la x15, test_5_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 5
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_5_data: .dword 0xc080000040400000
.text
test_6: flw f2, 8(s0)
  fsd f2, 16(s0)
  lw a0, 16(s0)
  lw a1, 20(s0)
  la x15, test_6_data
  lw x7, 0(x15)
  lw x15, 4(x15)
  li gp, 6
  bne a0, x7, fail
  bne a1, x15, fail
.data
  .align 3
test_6_data: .dword 0xffffffff40400000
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

tdat:
  .word 0xbf800000
  .word 0x40000000
  .word 0x40400000
  .word 0xc0800000
  .word 0xdeadbeef
  .word 0xcafebabe
  .word 0xabad1dea
  .word 0x1337d00d
