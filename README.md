# RISC-V Single-Cycle CPU

A 32-bit single-cycle processor implementing a subset of the RISC-V RV32I instruction set, written in Verilog and simulated in Xilinx Vivado. Every instruction completes in one clock cycle: fetch, decode, execute, memory access and write-back all happen between two clock edges.

This is the first stage of a larger project. A 5-stage pipelined version (IF, ID, EX, MEM, WB) is planned as the next step.

## Supported Instructions

| Type | Instructions |
|------|--------------|
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| I-type (ALU) | `addi`, `andi`, `ori`, `slti` |
| I-type (load) | `lw` |
| S-type | `sw` |
| B-type | `beq` |
| J-type | `jal` |

## How It Works

1. **Fetch:** the program counter (PC) addresses instruction memory and returns a 32-bit instruction. PC+4 is computed in parallel.
2. **Decode:** the main decoder (`maindec`) reads the opcode and produces the control signals. The ALU decoder (`aludec`) combines `ALUOp`, `funct3` and `funct7` to pick the ALU operation.
3. **Execute:** the register file supplies two operands, the extend unit builds the immediate for the instruction format, and the ALU computes a result, a memory address, or a branch comparison.
4. **Memory:** `lw` reads and `sw` writes data memory.
5. **Write-back:** the result comes from the ALU, data memory, or PC+4 (for `jal`) and is written to the register file.
6. **Next PC:** PC+4 normally, the branch target if `beq` is taken, or the jump target for `jal`.

## Control Signals

| Instruction | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp | Jump |
|-------------|----------|--------|--------|----------|-----------|--------|-------|------|
| `lw` | 1 | 00 | 1 | 0 | 01 | 0 | 00 | 0 |
| `sw` | 0 | 01 | 1 | 1 | 00 | 0 | 00 | 0 |
| R-type | 1 | xx | 0 | 0 | 00 | 0 | 10 | 0 |
| `beq` | 0 | 10 | 0 | 0 | 00 | 1 | 01 | 0 |
| I-type ALU | 1 | 00 | 1 | 0 | 00 | 0 | 10 | 0 |
| `jal` | 1 | 11 | 0 | 0 | 10 | 0 | 00 | 1 |

## ALU Operations

| ALUControl | Operation | Used by |
|------------|-----------|---------|
| 000 | add | `add`, `addi`, `lw`, `sw`, `jal` |
| 001 | subtract | `sub`, `beq` |
| 010 | and | `and`, `andi` |
| 011 | or | `or`, `ori` |
| 101 | set less than | `slt`, `slti` |

## Repository Structure

```
.
├── src/        # Verilog design files
├── tb/         # Testbench
├── programs/   # Test program
└── README.md
```

| File | Purpose |
|------|---------|
| `src/top.v` | Top level: CPU connected to instruction and data memory |
| `src/riscv_single.v` | Processor core (controller + datapath) |
| `src/controller.v` | Combines the main decoder and ALU decoder |
| `src/maindec.v` | Opcode to control signals |
| `src/aludec.v` | Selects the ALU operation |
| `src/datapath.v` | Connects PC, register file, ALU, extend unit and muxes |
| `src/alu.v` | Arithmetic logic unit |
| `src/regfile.v` | 32 x 32-bit register file |
| `src/extend.v` | Immediate extension for I, S, B and J formats |
| `src/memories.v` | Instruction and data memory |
| `src/building_blocks.v` | Muxes, adders and flip-flops |
| `tb/testbench.v` | Testbench that drives clock and reset |
| `programs/riscvtest.mem` | Test program loaded into instruction memory |
| `programs/riscvtest.txt` | Same program as plain hex, one instruction per line |

## Test Program

The test program (21 instructions) uses every supported instruction: it sets up registers with `addi`, combines them with `or`, `and`, `add`, `slt` and `sub`, exercises `beq` in both taken and not-taken cases, stores and loads with `sw` and `lw`, and finishes with a `jal` and a final store. It ends in an infinite loop (`beq` to itself).

## References

- Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*
- Patterson & Hennessy, *Computer Organization and Design: RISC-V Edition*
- [RISC-V ISA Specification](https://riscv.org/technical/specifications/)
