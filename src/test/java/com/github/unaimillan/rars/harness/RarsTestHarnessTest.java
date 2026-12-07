package com.github.unaimillan.rars.harness;

import com.github.unaimillan.rars.api.Options;
import com.github.unaimillan.rars.simulator.Simulator;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.OptionalInt;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Unit tests for {@link RarsTestHarness} and {@link AssemblyTestHeader}.
 */
class RarsTestHarnessTest {

    @Test
    void stdinAndStdoutDirectivesFeedAndVerifySimulator(@TempDir Path tempDir) throws IOException {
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

        AssemblyTestResult result = RarsTestHarness.runFile(testFile, false);
        result.assertPassed("stdin_test.s");
        assertEquals(Simulator.Reason.NORMAL_TERMINATION, result.getTerminationReason());
        assertEquals(RarsTestHarness.EXPECTED_PASS_EXIT_CODE, result.getExitCode());
        assertEquals("hello\n", result.getStdout());
    }

    @Test
    void maxStepsDirectiveOverridesBaseOptionsWithoutMutatingThem(@TempDir Path tempDir) throws IOException {
        Path cappedFile = tempDir.resolve("maxsteps_capped.s");
        String cappedSource = "#maxsteps:5\n"
                + "#selfmod\n"
                + ".text\n"
                + "main:\n"
                + "    j main\n";
        Files.write(cappedFile, cappedSource.getBytes(StandardCharsets.UTF_8));

        RarsTestHarness.configureIsa(false);
        Options baseOptions = RarsTestHarness.defaultOptions();
        baseOptions.maxSteps = 5;
        baseOptions.selfModifyingCode = false;

        AssemblyTestResult cappedResult = RarsTestHarness.runFile(cappedFile, baseOptions);
        assertFalse(cappedResult.isPassed());
        assertEquals(Simulator.Reason.MAX_STEPS, cappedResult.getTerminationReason());
        assertEquals(5, baseOptions.maxSteps);
        assertFalse(baseOptions.selfModifyingCode);

        Path overriddenFile = tempDir.resolve("maxsteps_override.s");
        String overriddenSource = "#maxsteps:100\n"
                + "#selfmod\n"
                + ".text\n"
                + "main:\n"
                + "    li t0, 10\n"
                + "loop:\n"
                + "    addi t0, t0, -1\n"
                + "    bnez t0, loop\n"
                + "    li a0, 42\n"
                + "    li a7, 93\n"
                + "    ecall\n";
        Files.write(overriddenFile, overriddenSource.getBytes(StandardCharsets.UTF_8));

        AssemblyTestResult overriddenResult = RarsTestHarness.runFile(overriddenFile, baseOptions);
        overriddenResult.assertPassed("maxsteps_override.s");
        assertEquals(5, baseOptions.maxSteps);
        assertFalse(baseOptions.selfModifyingCode);
    }

    @Test
    void emptyAndCommentOnlyFilesDoNotThrowNpe(@TempDir Path tempDir) throws IOException {
        Path emptyFile = tempDir.resolve("empty.s");
        Files.write(emptyFile, new byte[0]);

        Path commentOnlyFile = tempDir.resolve("comments_only.s");
        Files.write(commentOnlyFile, "# comment only\n# second comment\n".getBytes(StandardCharsets.UTF_8));

        AssemblyTestHeader emptyHeader = AssemblyTestHeader.parse(emptyFile);
        assertFalse(emptyHeader.hasExpectedErrors());
        assertTrue(emptyHeader.getErrorLines().isEmpty());
        assertEquals("", emptyHeader.getStdin());
        assertEquals("", emptyHeader.getStdout());
        assertEquals("", emptyHeader.getStderr());
        assertFalse(emptyHeader.isSelfMod());
        assertEquals(OptionalInt.empty(), emptyHeader.getMaxSteps());

        AssemblyTestHeader commentHeader = AssemblyTestHeader.parse(commentOnlyFile);
        assertFalse(commentHeader.hasExpectedErrors());
        assertEquals(OptionalInt.empty(), commentHeader.getMaxSteps());

        assertDoesNotThrow(() -> {
            AssemblyTestResult emptyResult = RarsTestHarness.runFile(emptyFile, false);
            assertNotNull(emptyResult);
        });
        assertDoesNotThrow(() -> {
            AssemblyTestResult commentResult = RarsTestHarness.runFile(commentOnlyFile, false);
            assertNotNull(commentResult);
        });
    }
}
