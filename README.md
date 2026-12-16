# RISC-V-CORE

A 32-bit RISC-V (RV32I subset) processor in Verilog, simulated in Xilinx Vivado, built in two stages:

| Version | Description |
|---------|-------------|
| [Single-cycle](single_cycle) | Every instruction completes in one clock cycle |
| [5-stage pipelined](pipelined) | IF, ID, EX, MEM, WB with a hazard unit |

**Instructions supported:** `add`, `sub`, `and`, `or`, `slt`, `addi`, `lw`, `sw`, `beq`, `jal`

Each folder has its own README with details, source files, testbench and test program.

## Roadmap

- [x] Single-cycle CPU
- [x] 5-stage pipeline with hazard handling
- [x] FPGA implementation

## References

- Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*
- Patterson & Hennessy, *Computer Organization and Design: RISC-V Edition*
- [RISC-V ISA Specification](https://riscv.org/technical/specifications/)
