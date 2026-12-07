package com.github.unaimillan.rars.riscv;

import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.ProgramStatement;
import com.github.unaimillan.rars.Settings;
import com.github.unaimillan.rars.api.Options;
import com.github.unaimillan.rars.api.Program;
import com.github.unaimillan.rars.harness.RarsTestHarness;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Verifies instruction encoding, disassembly round-tripping, and pseudo-instruction expansion
 * across both RV32 and RV64 instruction sets.
 */
class InstructionEncodingTest {
    private static final int TEXT_BASE_ADDRESS = 0x400000;

    private static Options createEncodingOptions() {
        Options options = new Options();
        options.startAtMain = true;
        options.maxSteps = 500;
        options.selfModifyingCode = true;
        return options;
    }

    @ParameterizedTest(name = "RV64={0}")
    @ValueSource(booleans = {false, true})
    void basicInstructionsRoundTripThroughDisassembler(boolean rv64) {
        RarsTestHarness.configureIsa(rv64);
        Program program = new Program(createEncodingOptions());
        boolean previousSelfMod = Globals.getSettings().getBooleanSetting(Settings.Bool.SELF_MODIFYING_CODE_ENABLED);
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, true);

        List<String> errors = new ArrayList<>();
        try {
            for (Instruction instruction : Globals.instructionSet.getInstructionList()) {
                if (!(instruction instanceof BasicInstruction)) {
                    continue;
                }
                BasicInstruction basicInstruction = (BasicInstruction) instruction;
                BasicInstructionFormat format = basicInstruction.getInstructionFormat();
                if (format == BasicInstructionFormat.B_FORMAT || format == BasicInstructionFormat.J_FORMAT) {
                    continue;
                }

                String source = instruction.getExampleFormat();
                try {
                    program.assembleString(source);
                    program.setup(null, "");
                    int word = program.getMemory().getWord(TEXT_BASE_ADDRESS);
                    ProgramStatement disassembled = new ProgramStatement(word, TEXT_BASE_ADDRESS);
                    if (disassembled.getInstruction() == null) {
                        errors.add("Disassembler returned null instruction for \"" + source
                                + "\" (word=0x" + Integer.toHexString(word) + ")");
                        continue;
                    }

                    String decompiled = disassembled.getPrintableBasicAssemblyStatement();
                    if (decompiled.contains("invalid")) {
                        errors.add("Disassembler produced invalid statement for \"" + source
                                + "\": \"" + decompiled + "\"");
                        continue;
                    }

                    program.assembleString(decompiled);
                    program.setup(null, "");
                    int reassembledWord = program.getMemory().getWord(TEXT_BASE_ADDRESS);
                    if (word != reassembledWord) {
                        errors.add("Re-assembled machine word mismatch for \"" + source
                                + "\" (decompiled=\"" + decompiled
                                + "\", original=0x" + Integer.toHexString(word)
                                + ", reassembled=0x" + Integer.toHexString(reassembledWord) + ")");
                    }

                    if (!disassembled.getInstruction().equals(basicInstruction)) {
                        errors.add("Disassembled instruction mismatch for \"" + source
                                + "\" (expected=" + basicInstruction.getName()
                                + ", actual=" + disassembled.getInstruction().getName() + ")");
                    }
                } catch (Exception e) {
                    errors.add("Exception testing basic instruction \"" + source + "\": "
                            + e.getClass().getName() + ": " + e.getMessage());
                }
            }
        } finally {
            Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, previousSelfMod);
        }

        assertTrue(errors.isEmpty(),
                () -> "Basic instruction round-trip failures (RV64=" + rv64 + "):\n" + String.join("\n", errors));
    }

    @ParameterizedTest(name = "RV64={0}")
    @ValueSource(booleans = {false, true})
    void pseudoInstructionsAssembleAndRespondToRegisterSubstitutions(boolean rv64) {
        RarsTestHarness.configureIsa(rv64);
        Program program = new Program(createEncodingOptions());
        boolean previousSelfMod = Globals.getSettings().getBooleanSetting(Settings.Bool.SELF_MODIFYING_CODE_ENABLED);
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, true);

        List<String> errors = new ArrayList<>();
        int skips = 0;
        try {
            for (Instruction instruction : Globals.instructionSet.getInstructionList()) {
                if (!(instruction instanceof ExtendedInstruction)) {
                    continue;
                }
                String source = "label:" + instruction.getExampleFormat();
                try {
                    program.assembleString(source);
                    program.setup(null, "");
                    int first = program.getMemory().getWord(TEXT_BASE_ADDRESS);
                    int second = program.getMemory().getWord(TEXT_BASE_ADDRESS + 4);
                    ProgramStatement disassembled = new ProgramStatement(first, TEXT_BASE_ADDRESS);
                    if (disassembled.getInstruction() == null) {
                        errors.add("Disassembler returned null instruction for pseudo-instruction \"" + source
                                + "\" (firstWord=0x" + Integer.toHexString(first) + ")");
                        continue;
                    }
                    String decompiled = disassembled.getPrintableBasicAssemblyStatement();
                    if (decompiled.contains("invalid")) {
                        errors.add("Disassembler produced invalid statement for pseudo-instruction \"" + source
                                + "\": \"" + decompiled + "\"");
                        continue;
                    }

                    if (source.contains("t0") || source.contains("t1") || source.contains("t2") || source.contains("f1")) {
                        String substituted = source
                                .replace("t0", "x0")
                                .replace("t1", "x0")
                                .replace("t2", "x0")
                                .replace("f1", "f0");
                        program.assembleString(substituted);
                        program.setup(null, "");
                        int word1 = program.getMemory().getWord(TEXT_BASE_ADDRESS);
                        int word2 = program.getMemory().getWord(TEXT_BASE_ADDRESS + 4);
                        if (word1 == first && word2 == second) {
                            errors.add("Register substitution did not change assembled encoding for \"" + source
                                    + "\" (substituted=\"" + substituted + "\")");
                        }
                    } else {
                        skips++;
                    }
                } catch (Exception e) {
                    errors.add("Exception testing pseudo-instruction \"" + source + "\": "
                            + e.getClass().getName() + ": " + e.getMessage());
                }
            }
        } finally {
            Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, previousSelfMod);
        }

        assertTrue(errors.isEmpty(),
                () -> "Pseudo-instruction encoding failures (RV64=" + rv64 + "):\n" + String.join("\n", errors));
        assertEquals(10, skips, "Unexpected number of pseudo-instructions skipped for RV64=" + rv64);
    }
}
