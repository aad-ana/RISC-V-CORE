# RISC-V 5-Stage Pipelined CPU

A 32-bit 5-stage pipelined processor implementing a subset of the RISC-V RV32I instruction set, written in Verilog and simulated in Xilinx Vivado. Instructions overlap in the pipeline, so a new instruction can start every clock cycle instead of waiting for the previous one to finish. It is the pipelined version of the [single-cycle design](../single_cycle).

## Supported Instructions

| Type | Instructions |
|------|--------------|
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| I-type (ALU) | `addi`, `andi`, `ori`, `slti` |
| I-type (load) | `lw` |
| S-type | `sw` |
| B-type | `beq` |
| J-type | `jal` |

## Pipeline Stages

| Stage | Role |
|-------|------|
| IF | Fetch the instruction from instruction memory, compute PC+4 |
| ID | Decode, read the register file, generate the immediate |
| EX | ALU operation, branch/jump target calculation |
| MEM | Data memory read (`lw`) or write (`sw`) |
| WB | Write the result back to the register file |

Pipeline registers between the stages hold the data and control signals for each instruction as it moves along.

## Hazard Handling

`hazard_unit.v` detects and resolves pipeline hazards:

- **Data hazards:** forwarding from later stages back to EX [confirm]
- **Load-use hazards:** 1-cycle stall [confirm]
- **Control hazards:** flush of the wrongly fetched instructions when `beq` is taken or `jal` executes [confirm]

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
| `src/riscv_pipelined.v` | Pipelined processor core (controller + datapath + hazard unit) |
| `src/hazard_unit.v` | Forwarding, stall and flush logic |
| `src/controller.v` | Combines the main decoder and ALU decoder |
| `src/maindec.v` | Opcode to control signals |
| `src/aludec.v` | Selects the ALU operation |
| `src/datapath.v` | Pipelined datapath with the stage registers |
| `src/alu.v` | Arithmetic logic unit |
| `src/regfile.v` | 32 x 32-bit register file |
| `src/extend.v` | Immediate extension for I, S, B and J formats |
| `src/memories.v` | Instruction and data memory |
| `src/building_blocks.v` | Muxes, adders and flip-flops |
| `tb/testbench.v` | Testbench that drives clock and reset |
| `programs/riscvtest.mem` | Test program loaded into instruction memory |

## Test Program

The test program (25 instructions) uses every supported instruction: it sets up registers with `addi`, combines them with `add` and `sub`, exercises `beq` in both taken and not-taken cases, stores and loads with `sw` and `lw`, and finishes with a `jal` and a final store.  Because it contains back-to-back dependent instructions, it also exercises the hazard unit. 
