package com.github.unaimillan.rars.assembly;

import com.github.unaimillan.rars.harness.RarsTestHarness;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.TestFactory;

import java.util.Collection;

/**
 * Executes the core RARS assembly test programs under RV32.
 */
class BasicAssemblyTest {

    @TestFactory
    Collection<DynamicTest> basicTests() {
        return RarsTestHarness.buildDirectoryTests("/basic", false);
    }
}
