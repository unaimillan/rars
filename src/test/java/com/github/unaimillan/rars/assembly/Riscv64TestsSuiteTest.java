package com.github.unaimillan.rars.assembly;

import com.github.unaimillan.rars.harness.RarsTestHarness;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.TestFactory;

import java.util.Collection;

/**
 * Executes the riscv-tests RV64 ISA test suites.
 */
class Riscv64TestsSuiteTest {

    @TestFactory
    Collection<DynamicTest> rv64ui() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv64ui", true);
    }

    @TestFactory
    Collection<DynamicTest> rv64um() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv64um", true);
    }

    @TestFactory
    Collection<DynamicTest> rv64uf() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv64uf", true);
    }

    @TestFactory
    Collection<DynamicTest> rv64ud() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv64ud", true);
    }
}
