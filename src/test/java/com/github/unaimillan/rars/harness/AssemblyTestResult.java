package com.github.unaimillan.rars.harness;

import com.github.unaimillan.rars.simulator.Simulator;
import org.junit.jupiter.api.Assertions;

import java.util.Objects;

/**
 * Immutable outcome of assembling and simulating an assembly test file.
 */
public final class AssemblyTestResult {
    private final boolean passed;
    private final String failureMessage;
    private final Simulator.Reason terminationReason;
    private final int exitCode;
    private final String stdout;
    private final String stderr;

    private AssemblyTestResult(
            boolean passed,
            String failureMessage,
            Simulator.Reason terminationReason,
            int exitCode,
            String stdout,
            String stderr) {
        this.passed = passed;
        this.failureMessage = Objects.requireNonNull(failureMessage, "failureMessage");
        this.terminationReason = terminationReason;
        this.exitCode = exitCode;
        this.stdout = Objects.requireNonNull(stdout, "stdout");
        this.stderr = Objects.requireNonNull(stderr, "stderr");
    }

    public static AssemblyTestResult pass(
            Simulator.Reason terminationReason,
            int exitCode,
            String stdout,
            String stderr) {
        return new AssemblyTestResult(true, "", terminationReason, exitCode, stdout, stderr);
    }

    public static AssemblyTestResult passExpectedErrors() {
        return new AssemblyTestResult(true, "", null, 0, "", "");
    }

    public static AssemblyTestResult fail(String failureMessage) {
        return new AssemblyTestResult(false, failureMessage, null, 0, "", "");
    }

    public static AssemblyTestResult fail(
            String failureMessage,
            Simulator.Reason terminationReason,
            int exitCode,
            String stdout,
            String stderr) {
        return new AssemblyTestResult(false, failureMessage, terminationReason, exitCode, stdout, stderr);
    }

    public boolean isPassed() {
        return passed;
    }

    public String getFailureMessage() {
        return failureMessage;
    }

    public Simulator.Reason getTerminationReason() {
        return terminationReason;
    }

    public int getExitCode() {
        return exitCode;
    }

    public String getStdout() {
        return stdout;
    }

    public String getStderr() {
        return stderr;
    }

    /**
     * Asserts that the test passed, producing a detailed diagnostic message on failure.
     *
     * @param displayName human-readable test name
     */
    public void assertPassed(String displayName) {
        Assertions.assertTrue(passed, () -> formatDiagnostic(displayName));
    }

    private String formatDiagnostic(String displayName) {
        StringBuilder sb = new StringBuilder();
        sb.append("Assembly test failed");
        if (displayName != null && !displayName.isEmpty()) {
            sb.append(" [").append(displayName).append("]");
        }
        sb.append(": ").append(failureMessage);
        if (terminationReason != null) {
            sb.append("\n  terminationReason: ").append(terminationReason);
            sb.append("\n  exitCode: ").append(exitCode);
        }
        if (!stdout.isEmpty()) {
            sb.append("\n  stdout: \"").append(stdout).append("\"");
        }
        if (!stderr.isEmpty()) {
            sb.append("\n  stderr: \"").append(stderr).append("\"");
        }
        return sb.toString();
    }
}
