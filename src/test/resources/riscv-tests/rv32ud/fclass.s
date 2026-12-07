# See LICENSE for license details.
# See LICENSE for license details.
#*****************************************************************************
# fclass.S
#-----------------------------------------------------------------------------
# Test fclass.d instruction.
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
  fclass.d a0, f10
  li x7, 1
  bne a0, x7, fail
.data
  .align 3
test_2_data: .dword 0xfff0000000000000
.text
test_3: li gp, 3
  la a0, test_3_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 2
  bne a0, x7, fail
.data
  .align 3
test_3_data: .dword 0xbff0000000000000
.text
test_4: li gp, 4
  la a0, test_4_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 4
  bne a0, x7, fail
.data
  .align 3
test_4_data: .dword 0x800fffffffffffff
.text
test_5: li gp, 5
  la a0, test_5_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 8
  bne a0, x7, fail
.data
  .align 3
test_5_data: .dword 0x8000000000000000
.text
test_6: li gp, 6
  la a0, test_6_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 16
  bne a0, x7, fail
.data
  .align 3
test_6_data: .dword 0x0000000000000000
.text
test_7: li gp, 7
  la a0, test_7_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 32
  bne a0, x7, fail
.data
  .align 3
test_7_data: .dword 0x000fffffffffffff
.text
test_8: li gp, 8
  la a0, test_8_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 64
  bne a0, x7, fail
.data
  .align 3
test_8_data: .dword 0x3ff0000000000000
.text
test_9: li gp, 9
  la a0, test_9_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 128
  bne a0, x7, fail
.data
  .align 3
test_9_data: .dword 0x7ff0000000000000
.text
test_10: li gp, 10
  la a0, test_10_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 256
  bne a0, x7, fail
.data
  .align 3
test_10_data: .dword 0x7ff0000000000001
.text
test_11: li gp, 11
  la a0, test_11_data
  fld f10, 0(a0)
  fclass.d a0, f10
  li x7, 512
  bne a0, x7, fail
.data
  .align 3
test_11_data: .dword 0x7ff8000000000000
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
