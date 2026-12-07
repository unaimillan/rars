# See LICENSE for license details.
#*****************************************************************************
# move.S
#-----------------------------------------------------------------------------
# This test verifies that the fmv.s.x, fmv.x.s, and fsgnj[x|n].d instructions
# and the fcsr work properly.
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
test_2: li gp, 2
  csrwi fcsr, 1
  li a0, 0x00001234
  fssr a1, a0
  li x7, 1
  bne a1, x7, fail
test_3: li gp, 3
  frsr a0
  li x7, 52
  bne a0, x7, fail
test_4: li gp, 4
  frflags a0
  li x7, 20
  bne a0, x7, fail
test_5: li gp, 5
  csrrwi a0, frm, 2
  li x7, 1
  bne a0, x7, fail
test_6: li gp, 6
  frsr a0
  li x7, 84
  bne a0, x7, fail
test_7: li gp, 7
  csrrci a0, fflags, 4
  li x7, 20
  bne a0, x7, fail
test_8: li gp, 8
  frsr a0
  li x7, 80
  bne a0, x7, fail
test_10: li gp, 10
  li a1, 0x12345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_11: li gp, 11
  li a1, 0x12345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_12: li gp, 12
  li a1, 0x0000000092345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_13: li gp, 13
  li a1, 0x0000000092345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_20: li gp, 20
  li a1, 0x12345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjn.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_21: li gp, 21
  li a1, 0x12345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjn.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_22: li gp, 22
  li a1, 0x0000000092345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjn.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_23: li gp, 23
  li a1, 0x0000000092345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjn.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_30: li gp, 30
  li a1, 0x12345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjx.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_31: li gp, 31
  li a1, 0x12345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjx.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_32: li gp, 32
  li a1, 0x0000000092345678
  li a2, 0
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjx.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_33: li gp, 33
  li a1, 0x0000000092345678
  li a2, -1
  fmv.s.x f1, a1
  fmv.s.x f2, a2
  fsgnjx.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
  bne x0, gp, pass
fail: li a0, 1
  li a7, 93
  ecall
pass: li a0, 42
  li a7, 93
  ecall

.data
.data
