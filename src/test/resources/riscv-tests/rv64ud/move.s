# See LICENSE for license details.
#*****************************************************************************
# move.S
#-----------------------------------------------------------------------------
# This test verifies that fmv.d.x, fmv.x.d, and fsgnj[x|n].d work properly.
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
#TODO: make 32-bit compatible version
test_10: li gp, 10
  li a1, 0x123456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_0
  j fail
_far_0:
test_11: li gp, 11
  li a1, 0x123456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_1
  j fail
_far_1:
test_12: li gp, 12
  li a1, 0x923456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_2
  j fail
_far_2:
test_13: li gp, 13
  li a1, 0x923456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_3
  j fail
_far_3:
test_20: li gp, 20
  li a1, 0x123456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjn.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_4
  j fail
_far_4:
test_21: li gp, 21
  li a1, 0x123456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjn.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_5
  j fail
_far_5:
test_22: li gp, 22
  li a1, 0x923456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjn.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_6
  j fail
_far_6:
test_23: li gp, 23
  li a1, 0x923456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjn.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_7
  j fail
_far_7:
test_30: li gp, 30
  li a1, 0x123456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjx.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_8
  j fail
_far_8:
test_31: li gp, 31
  li a1, 0x123456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjx.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_9
  j fail
_far_9:
test_32: li gp, 32
  li a1, 0x923456789abcdef0
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjx.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x923456789abcdef0
  beq a0, x7, _far_10
  j fail
_far_10:
test_33: li gp, 33
  li a1, 0x923456789abcdef0
  li a2, -1
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnjx.d f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0x123456789abcdef0
  beq a0, x7, _far_11
  j fail
_far_11:
test_40: li gp, 40
  li a1, 0x7ffffffe12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  beq a0, x7, _far_12
  j fail
_far_12:
test_140: li gp, 140
  li a1, 0x7ffffffe12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  beq a0, x7, _far_13
  j fail
_far_13:
test_41: li gp, 41
  li a1, 0xfffffffe12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  beq a0, x7, _far_14
  j fail
_far_14:
test_141: li gp, 141
  li a1, 0xfffffffe12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  beq a0, x7, _far_15
  j fail
_far_15:
test_42: li gp, 42
  li a1, 0x7fffffff12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  beq a0, x7, _far_16
  j fail
_far_16:
test_142: li gp, 142
  li a1, 0x7fffffff12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  beq a0, x7, _far_17
  j fail
_far_17:
test_43: li gp, 43
  li a1, 0xffffffff12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  beq a0, x7, _far_18
  j fail
_far_18:
test_143: li gp, 143
  li a1, 0xffffffff12345678
  li a2, 0
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff12345678
  beq a0, x7, _far_19
  j fail
_far_19:
test_50: li gp, 50
  li a1, 0x7ffffffe12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  bne a0, x7, fail
test_150: li gp, 150
  li a1, 0x7ffffffe12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  bne a0, x7, fail
test_51: li gp, 51
  li a1, 0xfffffffe12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  bne a0, x7, fail
test_151: li gp, 151
  li a1, 0xfffffffe12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  bne a0, x7, fail
test_52: li gp, 52
  li a1, 0x7fffffff12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x7fc00000
  bne a0, x7, fail
test_152: li gp, 152
  li a1, 0x7fffffff12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff7fc00000
  bne a0, x7, fail
test_53: li gp, 53
  li a1, 0xffffffff12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_153: li gp, 153
  li a1, 0xffffffff12345678
  li a2, 0x0000000080000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff12345678
  bne a0, x7, fail
test_60: li gp, 60
  li a1, 0x7ffffffe12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffffffc00000
  bne a0, x7, fail
test_160: li gp, 160
  li a1, 0x7ffffffe12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffffffc00000
  bne a0, x7, fail
test_61: li gp, 61
  li a1, 0xfffffffe12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffffffc00000
  bne a0, x7, fail
test_161: li gp, 161
  li a1, 0xfffffffe12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffffffc00000
  bne a0, x7, fail
test_62: li gp, 62
  li a1, 0xffffffff12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_162: li gp, 162
  li a1, 0xffffffff12345678
  li a2, 0xffffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff92345678
  bne a0, x7, fail
test_63: li gp, 63
  li a1, 0xffffffff12345678
  li a2, 0x7fffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.s a0, f0
  li x7, 0x12345678
  bne a0, x7, fail
test_163: li gp, 163
  li a1, 0xffffffff12345678
  li a2, 0x7fffffff80000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.s f0, f1, f2
  fmv.x.d a0, f0
  li x7, 0xffffffff12345678
  bne a0, x7, fail
test_70: li gp, 70
  li a1, 0xffffffff11111111
  li a2, 0xffffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_0
  fmv.x.s a0, f0
_L1_0:
  li x7, 0x11111111
  bne a0, x7, fail
test_170: li gp, 170
  li a1, 0xffffffff11111111
  li a2, 0xffffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_1:
  li x7, 0xffffffff11111111
  bne a0, x7, fail
test_71: li gp, 71
  li a1, 0xffffffff11111111
  li a2, 0x7fffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, 0
  bnez a0, _L1_2
  fmv.x.s a0, f0
_L1_2:
  li x7, 0x11111111
  bne a0, x7, fail
test_171: li gp, 171
  li a1, 0xffffffff11111111
  li a2, 0x7fffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_3:
  li x7, 0x7fffffff11111111
  bne a0, x7, fail
test_72: li gp, 72
  li a1, 0xffffffff11111111
  li a2, 0xffffffff91111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_4
  fmv.x.s a0, f0
_L1_4:
  li x7, 0x11111111
  bne a0, x7, fail
test_172: li gp, 172
  li a1, 0xffffffff11111111
  li a2, 0xffffffff91111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_5:
  li x7, 0xffffffff11111111
  bne a0, x7, fail
test_73: li gp, 73
  li a1, 0xffffffff11111111
  li a2, 0x8000000000000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_6
  fmv.x.s a0, f0
_L1_6:
  li x7, 0x11111111
  bne a0, x7, fail
test_173: li gp, 173
  li a1, 0xffffffff11111111
  li a2, 0x8000000000000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_7:
  li x7, 0xffffffff11111111
  bne a0, x7, fail
test_74: li gp, 74
  li a1, 0x7fffffff11111111
  li a2, 0xffffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_8
  fmv.x.s a0, f0
_L1_8:
  li x7, 0x11111111
  bne a0, x7, fail
test_174: li gp, 174
  li a1, 0x7fffffff11111111
  li a2, 0xffffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_9:
  li x7, 0xffffffff11111111
  bne a0, x7, fail
test_75: li gp, 75
  li a1, 0x7fffffff11111111
  li a2, 0x7fffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, 0
  bnez a0, _L1_10
  fmv.x.s a0, f0
_L1_10:
  li x7, 0x11111111
  bne a0, x7, fail
test_175: li gp, 175
  li a1, 0x7fffffff11111111
  li a2, 0x7fffffff11111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_11:
  li x7, 0x7fffffff11111111
  bne a0, x7, fail
test_76: li gp, 76
  li a1, 0x7fffffff11111111
  li a2, 0xffffffff91111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_12
  fmv.x.s a0, f0
_L1_12:
  li x7, 0x11111111
  bne a0, x7, fail
test_176: li gp, 176
  li a1, 0x7fffffff11111111
  li a2, 0xffffffff91111111
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_13:
  li x7, 0xffffffff11111111
  bne a0, x7, fail
test_77: li gp, 77
  li a1, 0x7fffffff11111111
  li a2, 0x8000000000000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  feq.s a0, f0, f0
  addi a0, a0, -1
  bnez a0, _L1_14
  fmv.x.s a0, f0
_L1_14:
  li x7, 0x11111111
  bne a0, x7, fail
test_177: li gp, 177
  li a1, 0x7fffffff11111111
  li a2, 0x8000000000000000
  fmv.d.x f1, a1
  fmv.d.x f2, a2
  fsgnj.d f0, f1, f2
  fmv.x.d a0, f0
_L1_15:
  li x7, 0xffffffff11111111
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
