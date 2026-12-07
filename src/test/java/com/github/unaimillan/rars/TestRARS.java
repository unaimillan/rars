package com.github.unaimillan.rars;

import com.github.unaimillan.rars.api.Options;
import com.github.unaimillan.rars.api.Program;
import com.github.unaimillan.rars.riscv.*;
import com.github.unaimillan.rars.simulator.Simulator;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestFactory;
import org.junit.jupiter.api.io.TempDir;

import java.io.*;
import java.net.URISyntaxException;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;

public class TestRARS {

    private static void configureIsa(boolean rv64) {
        Globals.initialize();
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.RV64_ENABLED, rv64);
        InstructionSet.rv64 = rv64;
        Globals.instructionSet.populate();
    }

    /**
     * Checks that programs from basic and riscv32 folders can be successfully executed under RV32.
     */
    @TestFactory
    Collection<DynamicTest> TestRISCV32() {
        return buildAssemblyTests(false, "/basic", "/riscv32");
    }

    /**
     * Checks that programs from the riscv64 folder can be successfully executed under RV64.
     */
    @TestFactory
    Collection<DynamicTest> TestRISCV64() {
        return buildAssemblyTests(true, "/riscv64");
    }

    private Collection<DynamicTest> buildAssemblyTests(boolean rv64, String... resourceFolders) {
        List<DynamicTest> dynamicTests = new ArrayList<>();
        for (String testResource : resourceFolders) {
            URL resource = TestRARS.class.getResource(testResource);
            assertNotNull(resource, "Resource directory does not exist: " + testResource);

            File dir;
            try {
                dir = new File(resource.toURI());
            } catch (URISyntaxException e) {
                throw new IllegalStateException("Invalid URI for test resource: " + testResource, e);
            }

            File[] tests = dir.listFiles(
                    test -> test.isFile() && test.getName().toLowerCase(Locale.ROOT).endsWith(".s")
            );
            assertNotNull(tests, "Unable to list test files in " + testResource);
            assertTrue(tests.length > 0, "No assembly test files found in " + testResource);

            Arrays.sort(tests, Comparator.comparing(File::getName));
            for (File test : tests) {
                dynamicTests.add(DynamicTest.dynamicTest(testResource + "/" + test.getName(), () -> {
                    configureIsa(rv64);
                    Options opt = new Options();
                    opt.startAtMain = true;
                    opt.maxSteps = 1000;
                    String errors = run(test.getPath(), opt);
                    assertTrue(errors.isEmpty(), errors);
                }));
            }
        }
        return dynamicTests;
    }

    private static final class TestHeader {
        int[] errorLines;
        String stdin = "";
        String stdout = "";
        String stderr = "";
        boolean selfMod = false;
    }

    private static TestHeader parseHeader(String path) throws IOException {
        TestHeader header = new TestHeader();
        try (BufferedReader br = new BufferedReader(new FileReader(path))) {
            String line = br.readLine();
            while (line != null && line.startsWith("#")) {
                if (line.startsWith("#error on lines:")) {
                    String[] linenumbers = line.replaceFirst("#error on lines:", "").split(",");
                    header.errorLines = new int[linenumbers.length];
                    for (int i = 0; i < linenumbers.length; i++) {
                        header.errorLines[i] = Integer.parseInt(linenumbers[i].trim());
                    }
                } else if (line.startsWith("#stdin:")) {
                    header.stdin = line.replaceFirst("#stdin:", "").replaceAll("\\\\n", "\n");
                } else if (line.startsWith("#stdout:")) {
                    header.stdout = line.replaceFirst("#stdout:", "").replaceAll("\\\\n", "\n");
                } else if (line.startsWith("#stderr:")) {
                    header.stderr = line.replaceFirst("#stderr:", "").replaceAll("\\\\n", "\n");
                } else if (line.trim().equals("#selfmod")) {
                    header.selfMod = true;
                }
                line = br.readLine();
            }
        }
        return header;
    }

    public static String run(String path, Options opt) {
        TestHeader header;
        try {
            header = parseHeader(path);
        } catch (FileNotFoundException fe) {
            return "Could not find " + path;
        } catch (IOException io) {
            return "Error reading " + path;
        }
        if (header.selfMod) {
            opt.selfModifyingCode = true;
        }
        return runWithHeader(path, new Program(opt), header);
    }

    public static String run(String path, Program p) {
        TestHeader header;
        try {
            header = parseHeader(path);
        } catch (FileNotFoundException fe) {
            return "Could not find " + path;
        } catch (IOException io) {
            return "Error reading " + path;
        }
        return runWithHeader(path, p, header);
    }

    private static String runWithHeader(String path, Program p, TestHeader header) {
        try {
            p.assemble(path);
            if (header.errorLines != null) {
                return "Expected assembly error, but successfully assembled " + path;
            }
            p.setup(null, header.stdin);
            Simulator.Reason r = p.simulate();
            if (r != Simulator.Reason.NORMAL_TERMINATION) {
                return "Ended abnormally while executing " + path;
            } else {
                if (p.getExitCode() != 42) {
                    return "Final exit code was wrong for " + path;
                }
                if (!p.getSTDOUT().equals(header.stdout)) {
                    return "STDOUT was wrong for " + path + "\n Expected \"" + header.stdout + "\" got \"" + p.getSTDOUT() + "\"";
                }
                if (!p.getSTDERR().equals(header.stderr)) {
                    return "STDERR was wrong for " + path;
                }
                return "";
            }
        } catch (AssemblyException ae) {
            if (header.errorLines == null) {
                return "Failed to assemble " + path;
            }
            if (ae.errors().errorCount() != header.errorLines.length) {
                return "Mismatched number of assembly errors in " + path;
            }
            Iterator<ErrorMessage> errors = ae.errors().getErrorMessages().iterator();
            for (int number : header.errorLines) {
                ErrorMessage error = null;
                while (errors.hasNext()) {
                    ErrorMessage candidate = errors.next();
                    if (!candidate.isWarning()) {
                        error = candidate;
                        break;
                    }
                }
                if (error == null) {
                    return "Missing expected error on line " + number + " in " + path;
                }
                if (error.getLine() != number) {
                    return "Expected error on line " + number + ". Found error on line " + error.getLine() + " in " + path;
                }
            }
            return "";
        } catch (SimulationException se) {
            return "Crashed while executing " + path;
        }
    }

    @Test
    void checkBinary() {
        configureIsa(false);
        Options opt = new Options();
        opt.startAtMain = true;
        opt.maxSteps = 500;
        opt.selfModifyingCode = true;
        Program p = new Program(opt);
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, true);

        List<String> errors = new ArrayList<>();
        ArrayList<Instruction> insts = Globals.instructionSet.getInstructionList();
        for (Instruction inst : insts) {
            if (inst instanceof BasicInstruction) {
                BasicInstruction binst = (BasicInstruction) inst;
                if (binst.getInstructionFormat() == BasicInstructionFormat.B_FORMAT ||
                        binst.getInstructionFormat() == BasicInstructionFormat.J_FORMAT)
                    continue;

                String program = inst.getExampleFormat();
                try {
                    p.assembleString(program);
                    p.setup(null, "");
                    int word = p.getMemory().getWord(0x400000);
                    ProgramStatement ps = new ProgramStatement(word, 0x400000);
                    if (ps.getInstruction() == null) {
                        errors.add("Error 1 on: " + program);
                        continue;
                    }
                    String decompiled = ps.getPrintableBasicAssemblyStatement();
                    if (decompiled.contains("invalid")) {
                        errors.add("Error 2 on: " + program);
                        continue;
                    }

                    p.assembleString(decompiled);
                    p.setup(null, "");
                    int word2 = p.getMemory().getWord(0x400000);
                    if (word != word2) {
                        errors.add("Error 3 on: " + program + " (decompiled: " + decompiled + ")");
                    }

                    if (!ps.getInstruction().equals(binst)) {
                        errors.add("Error 4 on: " + program);
                    }
                } catch (Exception e) {
                    errors.add("Error 5 on: " + program + " (" + e.getClass().getName() + ": " + e.getMessage() + ")");
                }
            }
        }
        assertTrue(errors.isEmpty(), () -> "checkBinary failures:\n" + String.join("\n", errors));
    }

    @Test
    void checkPseudo() {
        configureIsa(false);
        Options opt = new Options();
        opt.startAtMain = true;
        opt.maxSteps = 500;
        opt.selfModifyingCode = true;
        Program p = new Program(opt);
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.SELF_MODIFYING_CODE_ENABLED, true);

        List<String> errors = new ArrayList<>();
        ArrayList<Instruction> insts = Globals.instructionSet.getInstructionList();
        int skips = 0;
        for (Instruction inst : insts) {
            if (inst instanceof ExtendedInstruction) {
                String program = "label:" + inst.getExampleFormat();
                try {
                    p.assembleString(program);
                    p.setup(null, "");
                    int first = p.getMemory().getWord(0x400000);
                    int second = p.getMemory().getWord(0x400004);
                    ProgramStatement ps = new ProgramStatement(first, 0x400000);
                    if (ps.getInstruction() == null) {
                        errors.add("Error 11 on: " + program);
                        continue;
                    }
                    if (ps.getPrintableBasicAssemblyStatement().contains("invalid")) {
                        errors.add("Error 12 on: " + program);
                        continue;
                    }
                    if (program.contains("t0") || program.contains("t1") || program.contains("t2") || program.contains("f1")) {
                        // TODO: test that each register individually is meaningful and test every register.
                        // Currently this covers all instructions and is an alert if I made a trivial mistake.
                        String register_substitute = program.replaceAll("t0", "x0").replaceAll("t1", "x0").replaceAll("t2", "x0").replaceAll("f1", "f0");
                        p.assembleString(register_substitute);
                        p.setup(null, "");
                        int word1 = p.getMemory().getWord(0x400000);
                        int word2 = p.getMemory().getWord(0x400004);
                        if (word1 == first && word2 == second) {
                            errors.add("Error 13 on: " + program);
                        }
                    } else {
                        skips++;
                    }
                } catch (Exception e) {
                    errors.add("Error 14 on: " + program + " (" + e.getClass().getName() + ": " + e.getMessage() + ")");
                }
            }
        }
        assertTrue(errors.isEmpty(), () -> "checkPseudo failures:\n" + String.join("\n", errors));
        // 12 was the value when this test was written, if instructions are added that intentionally
        // don't have those registers in them add to the register list above or add to the count.
        // Updated to 10: because fsrmi and fsflagsi were removed
        assertEquals(10, skips, "Unexpected number of pseudo-instructions skipped.");
    }

    @Test
    void testStdinDirectiveFeedsSimulator(@TempDir Path tempDir) throws IOException {
        configureIsa(false);
        Path testFile = tempDir.resolve("stdin_test.s");
        String source = "#stdin:hello\\n\n"
                + "#stdout:hello\\n\n"
                + ".data\n"
                + "buf: .space 16\n"
                + ".text\n"
                + "main:\n"
                + "    li a7, 63\n"
                + "    li a0, 0\n"
                + "    la a1, buf\n"
                + "    li a2, 6\n"
                + "    ecall\n"
                + "    mv a2, a0\n"
                + "    li a7, 64\n"
                + "    li a0, 1\n"
                + "    la a1, buf\n"
                + "    ecall\n"
                + "    li a0, 42\n"
                + "    li a7, 93\n"
                + "    ecall\n";
        Files.write(testFile, source.getBytes(StandardCharsets.UTF_8));

        Options opt = new Options();
        opt.startAtMain = true;
        opt.maxSteps = 1000;
        String result = run(testFile.toString(), opt);
        assertEquals("", result);
    }

    @Test
    void testEmptyAndCommentOnlyFilesDoNotThrowNpe(@TempDir Path tempDir) throws IOException {
        configureIsa(false);
        Path emptyFile = tempDir.resolve("empty.s");
        Files.write(emptyFile, new byte[0]);

        Path commentOnlyFile = tempDir.resolve("comments_only.s");
        Files.write(commentOnlyFile, "# comment only\n# second comment\n".getBytes(StandardCharsets.UTF_8));

        Options opt = new Options();
        opt.startAtMain = true;
        opt.maxSteps = 1000;

        assertDoesNotThrow(() -> {
            String emptyResult = run(emptyFile.toString(), opt);
            assertNotNull(emptyResult);
        });
        assertDoesNotThrow(() -> {
            String commentResult = run(commentOnlyFile.toString(), opt);
            assertNotNull(commentResult);
        });
    }
}
