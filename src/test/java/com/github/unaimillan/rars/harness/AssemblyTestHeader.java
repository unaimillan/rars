package com.github.unaimillan.rars.harness;

import java.io.BufferedReader;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Objects;
import java.util.OptionalInt;

/**
 * Immutable test metadata parsed from leading {@code #} directive lines in an assembly test file.
 */
public final class AssemblyTestHeader {
    private static final String ERROR_LINES_PREFIX = "#error on lines:";
    private static final String STDIN_PREFIX = "#stdin:";
    private static final String STDOUT_PREFIX = "#stdout:";
    private static final String STDERR_PREFIX = "#stderr:";
    private static final String SELFMOD_DIRECTIVE = "#selfmod";
    private static final String MAXSTEPS_PREFIX = "#maxsteps:";

    private final List<Integer> errorLines;
    private final String stdin;
    private final String stdout;
    private final String stderr;
    private final boolean selfMod;
    private final Integer maxSteps;

    private AssemblyTestHeader(
            List<Integer> errorLines,
            String stdin,
            String stdout,
            String stderr,
            boolean selfMod,
            Integer maxSteps) {
        this.errorLines = Collections.unmodifiableList(new ArrayList<>(errorLines));
        this.stdin = stdin;
        this.stdout = stdout;
        this.stderr = stderr;
        this.selfMod = selfMod;
        this.maxSteps = maxSteps;
    }

    /**
     * Parses leading {@code #} metadata lines from the given assembly file.
     *
     * @param path path to the assembly test file
     * @return parsed header metadata
     * @throws IOException if reading the file fails
     */
    public static AssemblyTestHeader parse(Path path) throws IOException {
        Objects.requireNonNull(path, "path");
        List<Integer> errorLines = new ArrayList<>();
        String stdin = "";
        String stdout = "";
        String stderr = "";
        boolean selfMod = false;
        Integer maxSteps = null;

        try (BufferedReader reader = Files.newBufferedReader(path, StandardCharsets.UTF_8)) {
            String line = reader.readLine();
            while (line != null && line.startsWith("#")) {
                if (line.startsWith(ERROR_LINES_PREFIX)) {
                    String raw = line.substring(ERROR_LINES_PREFIX.length());
                    for (String part : raw.split(",")) {
                        String trimmed = part.trim();
                        if (!trimmed.isEmpty()) {
                            errorLines.add(Integer.valueOf(Integer.parseInt(trimmed)));
                        }
                    }
                } else if (line.startsWith(STDIN_PREFIX)) {
                    stdin = unescapeNewlines(line.substring(STDIN_PREFIX.length()));
                } else if (line.startsWith(STDOUT_PREFIX)) {
                    stdout = unescapeNewlines(line.substring(STDOUT_PREFIX.length()));
                } else if (line.startsWith(STDERR_PREFIX)) {
                    stderr = unescapeNewlines(line.substring(STDERR_PREFIX.length()));
                } else if (line.trim().equals(SELFMOD_DIRECTIVE)) {
                    selfMod = true;
                } else if (line.startsWith(MAXSTEPS_PREFIX)) {
                    String raw = line.substring(MAXSTEPS_PREFIX.length()).trim();
                    maxSteps = Integer.valueOf(Integer.parseInt(raw));
                }
                line = reader.readLine();
            }
        }

        return new AssemblyTestHeader(errorLines, stdin, stdout, stderr, selfMod, maxSteps);
    }

    private static String unescapeNewlines(String value) {
        return value.replace("\\n", "\n");
    }

    public List<Integer> getErrorLines() {
        return errorLines;
    }

    public boolean hasExpectedErrors() {
        return !errorLines.isEmpty();
    }

    public String getStdin() {
        return stdin;
    }

    public String getStdout() {
        return stdout;
    }

    public String getStderr() {
        return stderr;
    }

    public boolean isSelfMod() {
        return selfMod;
    }

    public OptionalInt getMaxSteps() {
        return maxSteps == null ? OptionalInt.empty() : OptionalInt.of(maxSteps.intValue());
    }
}
