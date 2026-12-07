# RISC-V ISA Tests (RARS-Adapted)

Generated from upstream [`riscv-software-src/riscv-tests`](https://github.com/riscv-software-src/riscv-tests.git).

- **Upstream Repository**: `https://github.com/riscv-software-src/riscv-tests.git`
- **Pinned Commit SHA**: `5cb0e0fb635eb5d5507850b5b7b9aaf807bc9040`
- **License**: See [LICENSE](./LICENSE) (BSD 3-Clause, copied from upstream)
- **Generation Command**:
  ```bash
  uv run python scripts/generate_riscv_tests.py
  ```

## Included Suites (157 tests)

| Suite | Tests |
| --- | ---: |
| `rv32ui` | 40 |
| `rv32um` | 8 |
| `rv32uf` | 11 |
| `rv32ud` | 10 |
| `rv64ui` | 52 |
| `rv64um` | 13 |
| `rv64uf` | 11 |
| `rv64ud` | 12 |
| **Total** | **157** |

## Excluded Tests (6 tests)

The following tests from `rv32ui` and `rv64ui` are excluded due to intentional architectural boundaries in RARS:

- `rv32ui/ma_data`: Expects unaligned memory accesses to succeed without trapping, whereas RARS enforces strict alignment and raises AddressErrorException.
- `rv32ui/fence_i`: Places executable instructions inside .data and jumps to them, whereas RARS strictly separates .text and .data even when self-modifying code is enabled.
- `rv32ui/fence`: Uses fence rw, rw / fence.tso / raw .word in .text, which RARS's current FENCE instruction parser does not accept.
- `rv64ui/ma_data`: Expects unaligned memory accesses to succeed without trapping, whereas RARS enforces strict alignment and raises AddressErrorException.
- `rv64ui/fence_i`: Places executable instructions inside .data and jumps to them, whereas RARS strictly separates .text and .data even when self-modifying code is enabled.
- `rv64ui/fence`: Uses fence rw, rw / fence.tso / raw .word in .text, which RARS's current FENCE instruction parser does not accept.
