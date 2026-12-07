# See LICENSE for license details.
#*****************************************************************************
# ld_st.S
#-----------------------------------------------------------------------------
# Test load and store instructions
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
# Bypassing Tests
#-------------------------------------------------------------
# Test sb and lb (signed byte)
test_2: li gp, 2
  la x2, tdat
  li x1, -35
  sb x1, 0(x2)
  lb x14, 0(x2)
  sb x14, 0(x2)
  lb x2, 0(x2)
  li x7, -35
  beq x2, x7, _far_0
  j fail
_far_0:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 0(x4)
  beq x4, x2, _far_1
  j fail
_far_1:
  lb x14, 0(x4)
  beq x14, x7, _far_2
  j fail
_far_2:
test_3: li gp, 3
  la x2, tdat
  li x1, -51
  sb x1, 1(x2)
  lb x14, 1(x2)
  sb x14, 1(x2)
  lb x2, 1(x2)
  li x7, -51
  beq x2, x7, _far_3
  j fail
_far_3:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 1(x4)
  beq x4, x2, _far_4
  j fail
_far_4:
  lb x14, 1(x4)
  beq x14, x7, _far_5
  j fail
_far_5:
test_4: li gp, 4
  la x2, tdat
  li x1, -52
  sb x1, 2(x2)
  lb x14, 2(x2)
  sb x14, 2(x2)
  lb x2, 2(x2)
  li x7, -52
  beq x2, x7, _far_6
  j fail
_far_6:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 2(x4)
  beq x4, x2, _far_7
  j fail
_far_7:
  lb x14, 2(x4)
  beq x14, x7, _far_8
  j fail
_far_8:
test_5: li gp, 5
  la x2, tdat
  li x1, -68
  sb x1, 3(x2)
  lb x14, 3(x2)
  sb x14, 3(x2)
  lb x2, 3(x2)
  li x7, -68
  beq x2, x7, _far_9
  j fail
_far_9:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 3(x4)
  beq x4, x2, _far_10
  j fail
_far_10:
  lb x14, 3(x4)
  beq x14, x7, _far_11
  j fail
_far_11:
test_6: li gp, 6
  la x2, tdat
  li x1, -69
  sb x1, 4(x2)
  lb x14, 4(x2)
  sb x14, 4(x2)
  lb x2, 4(x2)
  li x7, -69
  beq x2, x7, _far_12
  j fail
_far_12:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 4(x4)
  beq x4, x2, _far_13
  j fail
_far_13:
  lb x14, 4(x4)
  beq x14, x7, _far_14
  j fail
_far_14:
test_7: li gp, 7
  la x2, tdat
  li x1, -85
  sb x1, 5(x2)
  lb x14, 5(x2)
  sb x14, 5(x2)
  lb x2, 5(x2)
  li x7, -85
  beq x2, x7, _far_15
  j fail
_far_15:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 5(x4)
  beq x4, x2, _far_16
  j fail
_far_16:
  lb x14, 5(x4)
  beq x14, x7, _far_17
  j fail
_far_17:
test_8: li gp, 8
  la x2, tdat
  li x1, 51
  sb x1, 0(x2)
  lb x14, 0(x2)
  sb x14, 0(x2)
  lb x2, 0(x2)
  li x7, 51
  beq x2, x7, _far_18
  j fail
_far_18:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 0(x4)
  beq x4, x2, _far_19
  j fail
_far_19:
  lb x14, 0(x4)
  beq x14, x7, _far_20
  j fail
_far_20:
test_9: li gp, 9
  la x2, tdat
  li x1, 35
  sb x1, 1(x2)
  lb x14, 1(x2)
  sb x14, 1(x2)
  lb x2, 1(x2)
  li x7, 35
  beq x2, x7, _far_21
  j fail
_far_21:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 1(x4)
  beq x4, x2, _far_22
  j fail
_far_22:
  lb x14, 1(x4)
  beq x14, x7, _far_23
  j fail
_far_23:
test_10: li gp, 10
  la x2, tdat
  li x1, 34
  sb x1, 2(x2)
  lb x14, 2(x2)
  sb x14, 2(x2)
  lb x2, 2(x2)
  li x7, 34
  beq x2, x7, _far_24
  j fail
_far_24:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 2(x4)
  beq x4, x2, _far_25
  j fail
_far_25:
  lb x14, 2(x4)
  beq x14, x7, _far_26
  j fail
_far_26:
test_11: li gp, 11
  la x2, tdat
  li x1, 18
  sb x1, 3(x2)
  lb x14, 3(x2)
  sb x14, 3(x2)
  lb x2, 3(x2)
  li x7, 18
  beq x2, x7, _far_27
  j fail
_far_27:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 3(x4)
  beq x4, x2, _far_28
  j fail
_far_28:
  lb x14, 3(x4)
  beq x14, x7, _far_29
  j fail
_far_29:
test_12: li gp, 12
  la x2, tdat
  li x1, 17
  sb x1, 4(x2)
  lb x14, 4(x2)
  sb x14, 4(x2)
  lb x2, 4(x2)
  li x7, 17
  beq x2, x7, _far_30
  j fail
_far_30:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 4(x4)
  beq x4, x2, _far_31
  j fail
_far_31:
  lb x14, 4(x4)
  beq x14, x7, _far_32
  j fail
_far_32:
test_13: li gp, 13
  la x2, tdat
  li x1, 1
  sb x1, 5(x2)
  lb x14, 5(x2)
  sb x14, 5(x2)
  lb x2, 5(x2)
  li x7, 1
  beq x2, x7, _far_33
  j fail
_far_33:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 5(x4)
  beq x4, x2, _far_34
  j fail
_far_34:
  lb x14, 5(x4)
  beq x14, x7, _far_35
  j fail
_far_35:
# Test sb and lbu (unsigned byte)
test_14: li gp, 14
  la x2, tdat
  li x1, 51
  sb x1, 0(x2)
  lbu x14, 0(x2)
  sb x14, 0(x2)
  lbu x2, 0(x2)
  li x7, 51
  beq x2, x7, _far_36
  j fail
_far_36:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 0(x4)
  beq x4, x2, _far_37
  j fail
_far_37:
  lbu x14, 0(x4)
  beq x14, x7, _far_38
  j fail
_far_38:
test_15: li gp, 15
  la x2, tdat
  li x1, 35
  sb x1, 1(x2)
  lbu x14, 1(x2)
  sb x14, 1(x2)
  lbu x2, 1(x2)
  li x7, 35
  beq x2, x7, _far_39
  j fail
_far_39:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 1(x4)
  beq x4, x2, _far_40
  j fail
_far_40:
  lbu x14, 1(x4)
  beq x14, x7, _far_41
  j fail
_far_41:
test_16: li gp, 16
  la x2, tdat
  li x1, 34
  sb x1, 2(x2)
  lbu x14, 2(x2)
  sb x14, 2(x2)
  lbu x2, 2(x2)
  li x7, 34
  beq x2, x7, _far_42
  j fail
_far_42:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 2(x4)
  beq x4, x2, _far_43
  j fail
_far_43:
  lbu x14, 2(x4)
  beq x14, x7, _far_44
  j fail
_far_44:
test_17: li gp, 17
  la x2, tdat
  li x1, 18
  sb x1, 3(x2)
  lbu x14, 3(x2)
  sb x14, 3(x2)
  lbu x2, 3(x2)
  li x7, 18
  beq x2, x7, _far_45
  j fail
_far_45:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 3(x4)
  beq x4, x2, _far_46
  j fail
_far_46:
  lbu x14, 3(x4)
  beq x14, x7, _far_47
  j fail
_far_47:
test_18: li gp, 18
  la x2, tdat
  li x1, 17
  sb x1, 4(x2)
  lbu x14, 4(x2)
  sb x14, 4(x2)
  lbu x2, 4(x2)
  li x7, 17
  beq x2, x7, _far_48
  j fail
_far_48:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 4(x4)
  beq x4, x2, _far_49
  j fail
_far_49:
  lbu x14, 4(x4)
  beq x14, x7, _far_50
  j fail
_far_50:
test_19: li gp, 19
  la x2, tdat
  li x1, 1
  sb x1, 5(x2)
  lbu x14, 5(x2)
  sb x14, 5(x2)
  lbu x2, 5(x2)
  li x7, 1
  beq x2, x7, _far_51
  j fail
_far_51:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sb x1, 5(x4)
  beq x4, x2, _far_52
  j fail
_far_52:
  lbu x14, 5(x4)
  beq x14, x7, _far_53
  j fail
_far_53:
# Test sw and lw (signed word)
test_20: li gp, 20
  la x2, tdat
  li x1, 0xffffffffaabbccdd
  sw x1, 0(x2)
  lw x14, 0(x2)
  sw x14, 0(x2)
  lw x2, 0(x2)
  li x7, 0xffffffffaabbccdd
  beq x2, x7, _far_54
  j fail
_far_54:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 0(x4)
  beq x4, x2, _far_55
  j fail
_far_55:
  lw x14, 0(x4)
  beq x14, x7, _far_56
  j fail
_far_56:
test_21: li gp, 21
  la x2, tdat
  li x1, 0xffffffffdaabbccd
  sw x1, 4(x2)
  lw x14, 4(x2)
  sw x14, 4(x2)
  lw x2, 4(x2)
  li x7, 0xffffffffdaabbccd
  beq x2, x7, _far_57
  j fail
_far_57:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 4(x4)
  beq x4, x2, _far_58
  j fail
_far_58:
  lw x14, 4(x4)
  beq x14, x7, _far_59
  j fail
_far_59:
test_22: li gp, 22
  la x2, tdat
  li x1, 0xffffffffddaabbcc
  sw x1, 8(x2)
  lw x14, 8(x2)
  sw x14, 8(x2)
  lw x2, 8(x2)
  li x7, 0xffffffffddaabbcc
  beq x2, x7, _far_60
  j fail
_far_60:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 8(x4)
  beq x4, x2, _far_61
  j fail
_far_61:
  lw x14, 8(x4)
  beq x14, x7, _far_62
  j fail
_far_62:
test_23: li gp, 23
  la x2, tdat
  li x1, 0xffffffffcddaabbc
  sw x1, 12(x2)
  lw x14, 12(x2)
  sw x14, 12(x2)
  lw x2, 12(x2)
  li x7, 0xffffffffcddaabbc
  beq x2, x7, _far_63
  j fail
_far_63:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 12(x4)
  beq x4, x2, _far_64
  j fail
_far_64:
  lw x14, 12(x4)
  beq x14, x7, _far_65
  j fail
_far_65:
test_24: li gp, 24
  la x2, tdat
  li x1, 0xffffffffccddaabb
  sw x1, 16(x2)
  lw x14, 16(x2)
  sw x14, 16(x2)
  lw x2, 16(x2)
  li x7, 0xffffffffccddaabb
  beq x2, x7, _far_66
  j fail
_far_66:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 16(x4)
  beq x4, x2, _far_67
  j fail
_far_67:
  lw x14, 16(x4)
  beq x14, x7, _far_68
  j fail
_far_68:
test_25: li gp, 25
  la x2, tdat
  li x1, 0xffffffffbccddaab
  sw x1, 20(x2)
  lw x14, 20(x2)
  sw x14, 20(x2)
  lw x2, 20(x2)
  li x7, 0xffffffffbccddaab
  beq x2, x7, _far_69
  j fail
_far_69:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 20(x4)
  beq x4, x2, _far_70
  j fail
_far_70:
  lw x14, 20(x4)
  beq x14, x7, _far_71
  j fail
_far_71:
test_26: li gp, 26
  la x2, tdat
  li x1, 0x00112233
  sw x1, 0(x2)
  lw x14, 0(x2)
  sw x14, 0(x2)
  lw x2, 0(x2)
  li x7, 0x00112233
  beq x2, x7, _far_72
  j fail
_far_72:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 0(x4)
  beq x4, x2, _far_73
  j fail
_far_73:
  lw x14, 0(x4)
  beq x14, x7, _far_74
  j fail
_far_74:
test_27: li gp, 27
  la x2, tdat
  li x1, 0x30011223
  sw x1, 4(x2)
  lw x14, 4(x2)
  sw x14, 4(x2)
  lw x2, 4(x2)
  li x7, 0x30011223
  beq x2, x7, _far_75
  j fail
_far_75:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 4(x4)
  beq x4, x2, _far_76
  j fail
_far_76:
  lw x14, 4(x4)
  beq x14, x7, _far_77
  j fail
_far_77:
test_28: li gp, 28
  la x2, tdat
  li x1, 0x33001122
  sw x1, 8(x2)
  lw x14, 8(x2)
  sw x14, 8(x2)
  lw x2, 8(x2)
  li x7, 0x33001122
  beq x2, x7, _far_78
  j fail
_far_78:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 8(x4)
  beq x4, x2, _far_79
  j fail
_far_79:
  lw x14, 8(x4)
  beq x14, x7, _far_80
  j fail
_far_80:
test_29: li gp, 29
  la x2, tdat
  li x1, 0x23300112
  sw x1, 12(x2)
  lw x14, 12(x2)
  sw x14, 12(x2)
  lw x2, 12(x2)
  li x7, 0x23300112
  beq x2, x7, _far_81
  j fail
_far_81:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 12(x4)
  beq x4, x2, _far_82
  j fail
_far_82:
  lw x14, 12(x4)
  beq x14, x7, _far_83
  j fail
_far_83:
test_30: li gp, 30
  la x2, tdat
  li x1, 0x22330011
  sw x1, 16(x2)
  lw x14, 16(x2)
  sw x14, 16(x2)
  lw x2, 16(x2)
  li x7, 0x22330011
  beq x2, x7, _far_84
  j fail
_far_84:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 16(x4)
  beq x4, x2, _far_85
  j fail
_far_85:
  lw x14, 16(x4)
  beq x14, x7, _far_86
  j fail
_far_86:
test_31: li gp, 31
  la x2, tdat
  li x1, 0x12233001
  sw x1, 20(x2)
  lw x14, 20(x2)
  sw x14, 20(x2)
  lw x2, 20(x2)
  li x7, 0x12233001
  beq x2, x7, _far_87
  j fail
_far_87:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 20(x4)
  beq x4, x2, _far_88
  j fail
_far_88:
  lw x14, 20(x4)
  beq x14, x7, _far_89
  j fail
_far_89:
# Test sh and lh (signed halfword)
test_32: li gp, 32
  la x2, tdat
  li x1, 0xffffffffffffccdd
  sh x1, 0(x2)
  lh x14, 0(x2)
  sh x14, 0(x2)
  lh x2, 0(x2)
  li x7, 0xffffffffffffccdd
  beq x2, x7, _far_90
  j fail
_far_90:
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 0(x4)
  bne x4, x2, fail
  lh x14, 0(x4)
  bne x14, x7, fail
test_33: li gp, 33
  la x2, tdat
  li x1, 0xffffffffffffbccd
  sh x1, 2(x2)
  lh x14, 2(x2)
  sh x14, 2(x2)
  lh x2, 2(x2)
  li x7, 0xffffffffffffbccd
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 2(x4)
  bne x4, x2, fail
  lh x14, 2(x4)
  bne x14, x7, fail
test_34: li gp, 34
  la x2, tdat
  li x1, 0xffffffffffffbbcc
  sh x1, 4(x2)
  lh x14, 4(x2)
  sh x14, 4(x2)
  lh x2, 4(x2)
  li x7, 0xffffffffffffbbcc
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 4(x4)
  bne x4, x2, fail
  lh x14, 4(x4)
  bne x14, x7, fail
test_35: li gp, 35
  la x2, tdat
  li x1, 0xffffffffffffabbc
  sh x1, 6(x2)
  lh x14, 6(x2)
  sh x14, 6(x2)
  lh x2, 6(x2)
  li x7, 0xffffffffffffabbc
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 6(x4)
  bne x4, x2, fail
  lh x14, 6(x4)
  bne x14, x7, fail
test_36: li gp, 36
  la x2, tdat
  li x1, 0xffffffffffffaabb
  sh x1, 8(x2)
  lh x14, 8(x2)
  sh x14, 8(x2)
  lh x2, 8(x2)
  li x7, 0xffffffffffffaabb
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 8(x4)
  bne x4, x2, fail
  lh x14, 8(x4)
  bne x14, x7, fail
test_37: li gp, 37
  la x2, tdat
  li x1, 0xffffffffffffdaab
  sh x1, 10(x2)
  lh x14, 10(x2)
  sh x14, 10(x2)
  lh x2, 10(x2)
  li x7, 0xffffffffffffdaab
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 10(x4)
  bne x4, x2, fail
  lh x14, 10(x4)
  bne x14, x7, fail
test_38: li gp, 38
  la x2, tdat
  li x1, 0x00002233
  sh x1, 0(x2)
  lh x14, 0(x2)
  sh x14, 0(x2)
  lh x2, 0(x2)
  li x7, 0x00002233
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 0(x4)
  bne x4, x2, fail
  lh x14, 0(x4)
  bne x14, x7, fail
test_39: li gp, 39
  la x2, tdat
  li x1, 0x00001223
  sh x1, 2(x2)
  lh x14, 2(x2)
  sh x14, 2(x2)
  lh x2, 2(x2)
  li x7, 0x00001223
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 2(x4)
  bne x4, x2, fail
  lh x14, 2(x4)
  bne x14, x7, fail
test_40: li gp, 40
  la x2, tdat
  li x1, 0x00001122
  sh x1, 4(x2)
  lh x14, 4(x2)
  sh x14, 4(x2)
  lh x2, 4(x2)
  li x7, 0x00001122
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 4(x4)
  bne x4, x2, fail
  lh x14, 4(x4)
  bne x14, x7, fail
test_41: li gp, 41
  la x2, tdat
  li x1, 274
  sh x1, 6(x2)
  lh x14, 6(x2)
  sh x14, 6(x2)
  lh x2, 6(x2)
  li x7, 274
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 6(x4)
  bne x4, x2, fail
  lh x14, 6(x4)
  bne x14, x7, fail
test_42: li gp, 42
  la x2, tdat
  li x1, 17
  sh x1, 8(x2)
  lh x14, 8(x2)
  sh x14, 8(x2)
  lh x2, 8(x2)
  li x7, 17
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 8(x4)
  bne x4, x2, fail
  lh x14, 8(x4)
  bne x14, x7, fail
test_43: li gp, 43
  la x2, tdat
  li x1, 0x00003001
  sh x1, 10(x2)
  lh x14, 10(x2)
  sh x14, 10(x2)
  lh x2, 10(x2)
  li x7, 0x00003001
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 10(x4)
  bne x4, x2, fail
  lh x14, 10(x4)
  bne x14, x7, fail
# Test sh and lhu (unsigned halfword)
test_44: li gp, 44
  la x2, tdat
  li x1, 0x00002233
  sh x1, 0(x2)
  lhu x14, 0(x2)
  sh x14, 0(x2)
  lhu x2, 0(x2)
  li x7, 0x00002233
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 0(x4)
  bne x4, x2, fail
  lhu x14, 0(x4)
  bne x14, x7, fail
test_45: li gp, 45
  la x2, tdat
  li x1, 0x00001223
  sh x1, 2(x2)
  lhu x14, 2(x2)
  sh x14, 2(x2)
  lhu x2, 2(x2)
  li x7, 0x00001223
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 2(x4)
  bne x4, x2, fail
  lhu x14, 2(x4)
  bne x14, x7, fail
test_46: li gp, 46
  la x2, tdat
  li x1, 0x00001122
  sh x1, 4(x2)
  lhu x14, 4(x2)
  sh x14, 4(x2)
  lhu x2, 4(x2)
  li x7, 0x00001122
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 4(x4)
  bne x4, x2, fail
  lhu x14, 4(x4)
  bne x14, x7, fail
test_47: li gp, 47
  la x2, tdat
  li x1, 274
  sh x1, 6(x2)
  lhu x14, 6(x2)
  sh x14, 6(x2)
  lhu x2, 6(x2)
  li x7, 274
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 6(x4)
  bne x4, x2, fail
  lhu x14, 6(x4)
  bne x14, x7, fail
test_48: li gp, 48
  la x2, tdat
  li x1, 17
  sh x1, 8(x2)
  lhu x14, 8(x2)
  sh x14, 8(x2)
  lhu x2, 8(x2)
  li x7, 17
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 8(x4)
  bne x4, x2, fail
  lhu x14, 8(x4)
  bne x14, x7, fail
test_49: li gp, 49
  la x2, tdat
  li x1, 0x00003001
  sh x1, 10(x2)
  lhu x14, 10(x2)
  sh x14, 10(x2)
  lhu x2, 10(x2)
  li x7, 0x00003001
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sh x1, 10(x4)
  bne x4, x2, fail
  lhu x14, 10(x4)
  bne x14, x7, fail
# RV64-specific tests for ld, sd, and lwu
# Test sd and ld (doubleword)
test_50: li gp, 50
  la x2, tdat
  li x1, 0x0011223344556677
  sd x1, 0(x2)
  ld x14, 0(x2)
  sd x14, 0(x2)
  ld x2, 0(x2)
  li x7, 0x0011223344556677
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 0(x4)
  bne x4, x2, fail
  ld x14, 0(x4)
  bne x14, x7, fail
test_51: li gp, 51
  la x2, tdat
  li x1, 0x1122334455667788
  sd x1, 8(x2)
  ld x14, 8(x2)
  sd x14, 8(x2)
  ld x2, 8(x2)
  li x7, 0x1122334455667788
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 8(x4)
  bne x4, x2, fail
  ld x14, 8(x4)
  bne x14, x7, fail
test_52: li gp, 52
  la x2, tdat
  li x1, 0x2233445566778899
  sd x1, 16(x2)
  ld x14, 16(x2)
  sd x14, 16(x2)
  ld x2, 16(x2)
  li x7, 0x2233445566778899
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 16(x4)
  bne x4, x2, fail
  ld x14, 16(x4)
  bne x14, x7, fail
test_53: li gp, 53
  la x2, tdat
  li x1, 0x0abbccdd
  sd x1, 0(x2)
  ld x14, 0(x2)
  sd x14, 0(x2)
  ld x2, 0(x2)
  li x7, 0x0abbccdd
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 0(x4)
  bne x4, x2, fail
  ld x14, 0(x4)
  bne x14, x7, fail
test_54: li gp, 54
  la x2, tdat
  li x1, 0x0aabbccd
  sd x1, 8(x2)
  ld x14, 8(x2)
  sd x14, 8(x2)
  ld x2, 8(x2)
  li x7, 0x0aabbccd
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 8(x4)
  bne x4, x2, fail
  ld x14, 8(x4)
  bne x14, x7, fail
test_55: li gp, 55
  la x2, tdat
  li x1, 0x0daabbcc
  sd x1, 16(x2)
  ld x14, 16(x2)
  sd x14, 16(x2)
  ld x2, 16(x2)
  li x7, 0x0daabbcc
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 16(x4)
  bne x4, x2, fail
  ld x14, 16(x4)
  bne x14, x7, fail
test_56: li gp, 56
  la x2, tdat
  li x1, 0x0ddaabbc
  sd x1, 24(x2)
  ld x14, 24(x2)
  sd x14, 24(x2)
  ld x2, 24(x2)
  li x7, 0x0ddaabbc
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 24(x4)
  bne x4, x2, fail
  ld x14, 24(x4)
  bne x14, x7, fail
test_57: li gp, 57
  la x2, tdat
  li x1, 0x0cddaabb
  sd x1, 32(x2)
  ld x14, 32(x2)
  sd x14, 32(x2)
  ld x2, 32(x2)
  li x7, 0x0cddaabb
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 32(x4)
  bne x4, x2, fail
  ld x14, 32(x4)
  bne x14, x7, fail
test_58: li gp, 58
  la x2, tdat
  li x1, 0x0ccddaab
  sd x1, 40(x2)
  ld x14, 40(x2)
  sd x14, 40(x2)
  ld x2, 40(x2)
  li x7, 0x0ccddaab
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 40(x4)
  bne x4, x2, fail
  ld x14, 40(x4)
  bne x14, x7, fail
test_59: li gp, 59
  la x2, tdat
  li x1, 0x00112233
  sd x1, 0(x2)
  ld x14, 0(x2)
  sd x14, 0(x2)
  ld x2, 0(x2)
  li x7, 0x00112233
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 0(x4)
  bne x4, x2, fail
  ld x14, 0(x4)
  bne x14, x7, fail
test_60: li gp, 60
  la x2, tdat
  li x1, 0x30011223
  sd x1, 8(x2)
  ld x14, 8(x2)
  sd x14, 8(x2)
  ld x2, 8(x2)
  li x7, 0x30011223
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 8(x4)
  bne x4, x2, fail
  ld x14, 8(x4)
  bne x14, x7, fail
test_61: li gp, 61
  la x2, tdat
  li x1, 0x33001122
  sd x1, 16(x2)
  ld x14, 16(x2)
  sd x14, 16(x2)
  ld x2, 16(x2)
  li x7, 0x33001122
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 16(x4)
  bne x4, x2, fail
  ld x14, 16(x4)
  bne x14, x7, fail
test_62: li gp, 62
  la x2, tdat
  li x1, 0x23300112
  sd x1, 24(x2)
  ld x14, 24(x2)
  sd x14, 24(x2)
  ld x2, 24(x2)
  li x7, 0x23300112
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 24(x4)
  bne x4, x2, fail
  ld x14, 24(x4)
  bne x14, x7, fail
test_63: li gp, 63
  la x2, tdat
  li x1, 0x22330011
  sd x1, 32(x2)
  ld x14, 32(x2)
  sd x14, 32(x2)
  ld x2, 32(x2)
  li x7, 0x22330011
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 32(x4)
  bne x4, x2, fail
  ld x14, 32(x4)
  bne x14, x7, fail
test_64: li gp, 64
  la x2, tdat
  li x1, 0x12233001
  sd x1, 40(x2)
  ld x14, 40(x2)
  sd x14, 40(x2)
  ld x2, 40(x2)
  li x7, 0x12233001
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sd x1, 40(x4)
  bne x4, x2, fail
  ld x14, 40(x4)
  bne x14, x7, fail
# Test sw and lwu (unsigned word)
test_65: li gp, 65
  la x2, tdat
  li x1, 0x00112233
  sw x1, 0(x2)
  lwu x14, 0(x2)
  sw x14, 0(x2)
  lwu x2, 0(x2)
  li x7, 0x00112233
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 0(x4)
  bne x4, x2, fail
  lwu x14, 0(x4)
  bne x14, x7, fail
test_66: li gp, 66
  la x2, tdat
  li x1, 0x33001122
  sw x1, 8(x2)
  lwu x14, 8(x2)
  sw x14, 8(x2)
  lwu x2, 8(x2)
  li x7, 0x33001122
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 8(x4)
  bne x4, x2, fail
  lwu x14, 8(x4)
  bne x14, x7, fail
test_67: li gp, 67
  la x2, tdat
  li x1, 0x30011223
  sw x1, 4(x2)
  lwu x14, 4(x2)
  sw x14, 4(x2)
  lwu x2, 4(x2)
  li x7, 0x30011223
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 4(x4)
  bne x4, x2, fail
  lwu x14, 4(x4)
  bne x14, x7, fail
test_68: li gp, 68
  la x2, tdat
  li x1, 0x23300112
  sw x1, 12(x2)
  lwu x14, 12(x2)
  sw x14, 12(x2)
  lwu x2, 12(x2)
  li x7, 0x23300112
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 12(x4)
  bne x4, x2, fail
  lwu x14, 12(x4)
  bne x14, x7, fail
test_69: li gp, 69
  la x2, tdat
  li x1, 0x22330011
  sw x1, 16(x2)
  lwu x14, 16(x2)
  sw x14, 16(x2)
  lwu x2, 16(x2)
  li x7, 0x22330011
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 16(x4)
  bne x4, x2, fail
  lwu x14, 16(x4)
  bne x14, x7, fail
test_70: li gp, 70
  la x2, tdat
  li x1, 0x12233001
  sw x1, 20(x2)
  lwu x14, 20(x2)
  sw x14, 20(x2)
  lwu x2, 20(x2)
  li x7, 0x12233001
  bne x2, x7, fail
  la x2, tdat
  sd x2, 8(x2)
  ld x4, 8(x2)
  sw x1, 20(x4)
  bne x4, x2, fail
  lwu x14, 20(x4)
  bne x14, x7, fail
  li a0, 239 # Immediate load for manual store test
  la a1, tdat # Load address of tdat
  sb a0, 3(a1) # Store byte at offset 3 of tdat
  lb a2, 3(a1) # Load byte back for verification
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
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
  .word 0xdeadbeef
