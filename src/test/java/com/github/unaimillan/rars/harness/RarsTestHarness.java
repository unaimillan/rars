package com.github.unaimillan.rars.harness;

import com.github.unaimillan.rars.AssemblyException;
import com.github.unaimillan.rars.ErrorMessage;
import com.github.unaimillan.rars.Globals;
import com.github.unaimillan.rars.Settings;
import com.github.unaimillan.rars.SimulationException;
import com.github.unaimillan.rars.api.Options;
import com.github.unaimillan.rars.api.Program;
import com.github.unaimillan.rars.riscv.InstructionSet;
import com.github.unaimillan.rars.simulator.Simulator;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.DynamicTest;

import java.io.IOException;
import java.net.URISyntaxException;
import java.net.URL;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

/**
 * Shared test harness for configuring the RISC-V ISA, executing assembly programs,
 * and building JUnit 5 dynamic test suites from resource directories.
 */
public final class RarsTestHarness {
    public static final int DEFAULT_MAX_STEPS = 50_000;
    public static final int EXPECTED_PASS_EXIT_CODE = 42;

    private RarsTestHarness() {
    }

    /**
     * Initializes RARS globals and configures the instruction set for RV32 or RV64.
     *
     * @param rv64 {@code true} for RV64, {@code false} for RV32
     */
    public static void configureIsa(boolean rv64) {
        Globals.initialize();
        Globals.getSettings().setBooleanSettingNonPersistent(Settings.Bool.RV64_ENABLED, rv64);
        InstructionSet.rv64 = rv64;
        Globals.instructionSet.populate();
    }

    /**
     * Returns default execution options for assembly test runs.
     */
    public static Options defaultOptions() {
        Options options = new Options();
        options.startAtMain = true;
        options.maxSteps = DEFAULT_MAX_STEPS;
        return options;
    }

    /**
     * Creates a defensive copy of the given {@link Options}.
     */
    public static Options copyOptions(Options src) {
        Objects.requireNonNull(src, "src");
        Options copy = new Options();
        copy.pseudo = src.pseudo;
        copy.warningsAreErrors = src.warningsAreErrors;
        copy.startAtMain = src.startAtMain;
        copy.selfModifyingCode = src.selfModifyingCode;
        copy.maxSteps = src.maxSteps;
        return copy;
    }

    /**
     * Configures the ISA and executes a single assembly test file using {@link #defaultOptions()}.
     */
    public static AssemblyTestResult runFile(Path path, boolean rv64) {
        configureIsa(rv64);
        return runFile(path, defaultOptions());
    }

    /**
     * Executes a single assembly test file against a copy of {@code baseOptions}.
     * Caller-provided options are never mutated when applying {@code #selfmod} or {@code #maxsteps:}.
     */
    public static AssemblyTestResult runFile(Path path, Options baseOptions) {
        Objects.requireNonNull(path, "path");
        Objects.requireNonNull(baseOptions, "baseOptions");

        AssemblyTestHeader header;
        try {
            header = AssemblyTestHeader.parse(path);
        } catch (IOException e) {
            return AssemblyTestResult.fail("Failed to read " + path + ": " + e.getMessage());
        }

        Options effectiveOptions = copyOptions(baseOptions);
        if (header.isSelfMod()) {
            effectiveOptions.selfModifyingCode = true;
        }
        if (header.getMaxSteps().isPresent()) {
            effectiveOptions.maxSteps = header.getMaxSteps().getAsInt();
        }

        Program program = new Program(effectiveOptions);
        boolean setupCompleted = false;
        try {
            program.assemble(path.toString());
            if (header.hasExpectedErrors()) {
                return AssemblyTestResult.fail(
                        "Expected assembly error(s) on lines " + header.getErrorLines()
                                + ", but assembled successfully");
            }
            program.setup(null, header.getStdin());
            setupCompleted = true;
            Simulator.Reason reason = program.simulate();
            int exitCode = program.getExitCode();
            String stdout = program.getSTDOUT();
            String stderr = program.getSTDERR();

            if (reason != Simulator.Reason.NORMAL_TERMINATION) {
                return AssemblyTestResult.fail(
                        "Ended abnormally with reason " + reason,
                        reason, exitCode, stdout, stderr);
            }
            if (exitCode != EXPECTED_PASS_EXIT_CODE) {
                return AssemblyTestResult.fail(
                        "Expected exit code " + EXPECTED_PASS_EXIT_CODE + " but got " + exitCode,
                        reason, exitCode, stdout, stderr);
            }
            if (!stdout.equals(header.getStdout())) {
                return AssemblyTestResult.fail(
                        "STDOUT mismatch: expected \"" + header.getStdout() + "\" but got \"" + stdout + "\"",
                        reason, exitCode, stdout, stderr);
            }
            if (!stderr.equals(header.getStderr())) {
                return AssemblyTestResult.fail(
                        "STDERR mismatch: expected \"" + header.getStderr() + "\" but got \"" + stderr + "\"",
                        reason, exitCode, stdout, stderr);
            }
            return AssemblyTestResult.pass(reason, exitCode, stdout, stderr);
        } catch (AssemblyException ae) {
            return validateAssemblyException(path, header, ae);
        } catch (SimulationException se) {
            String message = se.error() != null ? se.error().generateReport().trim() : se.getMessage();
            String stdout = setupCompleted ? program.getSTDOUT() : "";
            String stderr = setupCompleted ? program.getSTDERR() : "";
            return AssemblyTestResult.fail("Crashed while executing: " + message, null, 0, stdout, stderr);
        }
    }

    private static AssemblyTestResult validateAssemblyException(
            Path path,
            AssemblyTestHeader header,
            AssemblyException ae) {
        if (!header.hasExpectedErrors()) {
            return AssemblyTestResult.fail(
                    "Failed to assemble " + path + ":\n" + ae.errors().generateErrorReport());
        }

        List<ErrorMessage> actualErrors = new ArrayList<>();
        for (ErrorMessage message : ae.errors().getErrorMessages()) {
            if (!message.isWarning()) {
                actualErrors.add(message);
            }
        }

        List<Integer> expectedLines = header.getErrorLines();
        if (actualErrors.size() != expectedLines.size()) {
            return AssemblyTestResult.fail(
                    "Expected " + expectedLines.size() + " assembly error(s) on lines " + expectedLines
                            + ", but got " + actualErrors.size() + ":\n" + ae.errors().generateErrorReport());
        }

        for (int i = 0; i < expectedLines.size(); i++) {
            int expectedLine = expectedLines.get(i).intValue();
            int actualLine = actualErrors.get(i).getLine();
            if (actualLine != expectedLine) {
                return AssemblyTestResult.fail(
                        "Expected error on line " + expectedLine + ", but found error on line " + actualLine
                                + ":\n" + actualErrors.get(i).generateReport());
            }
        }

        return AssemblyTestResult.passExpectedErrors();
    }

    /**
     * Builds JUnit 5 dynamic tests for every {@code .s} / {@code .S} file in a classpath resource directory.
     *
     * @param resourceDir classpath resource directory (e.g. {@code "/riscv-tests/rv64um"})
     * @param rv64        {@code true} to run under RV64, {@code false} for RV32
     * @return ordered collection of dynamic tests
     */
    public static Collection<DynamicTest> buildDirectoryTests(String resourceDir, boolean rv64) {
        Objects.requireNonNull(resourceDir, "resourceDir");
        URL resource = RarsTestHarness.class.getResource(resourceDir);
        Assertions.assertNotNull(resource, "Resource directory does not exist: " + resourceDir);

        Path dir;
        try {
            dir = Paths.get(resource.toURI());
        } catch (URISyntaxException e) {
            throw new IllegalStateException("Invalid URI for test resource: " + resourceDir, e);
        }

        List<Path> testFiles;
        try (Stream<Path> stream = Files.list(dir)) {
            testFiles = stream
                    .filter(Files::isRegularFile)
                    .filter(RarsTestHarness::isAssemblyFile)
                    .sorted(Comparator.comparing(path -> path.getFileName().toString()))
                    .collect(Collectors.toList());
        } catch (IOException e) {
            throw new IllegalStateException("Unable to list test files in " + resourceDir, e);
        }

        Assertions.assertFalse(testFiles.isEmpty(), "No assembly test files found in " + resourceDir);

        String dirLabel = dir.getFileName() != null ? dir.getFileName().toString() : resourceDir;
        List<DynamicTest> dynamicTests = new ArrayList<>(testFiles.size());
        for (Path testFile : testFiles) {
            String displayName = dirLabel + "/" + testFile.getFileName().toString();
            dynamicTests.add(DynamicTest.dynamicTest(
                    displayName,
                    () -> runFile(testFile, rv64).assertPassed(displayName)));
        }
        return dynamicTests;
    }

    private static boolean isAssemblyFile(Path path) {
        Path fileName = path.getFileName();
        return fileName != null && fileName.toString().toLowerCase(Locale.ROOT).endsWith(".s");
    }
}
