package com.github.unaimillan.rars.assembly;

import com.github.unaimillan.rars.harness.RarsTestHarness;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.TestFactory;

import java.util.Collection;

/**
 * Executes the riscv-tests RV32 ISA test suites.
 */
class Riscv32TestsSuiteTest {

    @TestFactory
    Collection<DynamicTest> rv32ui() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv32ui", false);
    }

    @TestFactory
    Collection<DynamicTest> rv32um() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv32um", false);
    }

    @TestFactory
    Collection<DynamicTest> rv32uf() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv32uf", false);
    }

    @TestFactory
    Collection<DynamicTest> rv32ud() {
        return RarsTestHarness.buildDirectoryTests("/riscv-tests/rv32ud", false);
    }
}
