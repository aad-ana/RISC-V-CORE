# RISC-V 5-Stage Pipelined CPU

A 32-bit 5-stage pipelined processor implementing a subset of RISC-V RV32I, written in Verilog and simulated in Xilinx Vivado. It is the pipelined version of the [single-cycle design](../single_cycle).

## Pipeline Stages

| Stage | Role |
|-------|------|
| IF | Fetch instruction, compute PC+4 |
| ID | Decode, read registers, generate immediate |
| EX | ALU operation, branch/jump target |
| MEM | Data memory read/write |
| WB | Write result back to register file |

## Hazard Handling

`hazard_unit.v` handles pipeline hazards:
- **Data hazards:** forwarding to EX [confirm]
- **Load-use hazards:** 1-cycle stall [confirm]
- **Control hazards:** flush on taken `beq` / `jal` [confirm]

## Supported Instructions

`add`, `sub`, `and`, `or`, `slt`, `addi`, `andi`, `ori`, `slti`, `lw`, `sw`, `beq`, `jal`

## Files

| File | Purpose |
|------|---------|
| `src/top.v` | Top level: CPU plus instruction and data memory |
| `src/riscv_pipelined.v` | Pipelined processor core |
| `src/hazard_unit.v` | Forwarding, stall and flush logic |
| `src/controller.v`, `maindec.v`, `aludec.v` | Control logic |
| `src/datapath.v` | Pipelined datapath with stage registers |
| `src/alu.v`, `regfile.v`, `extend.v` | ALU, register file, immediate extender |
| `src/memories.v`, `building_blocks.v` | Memories and basic components |
| `tb/testbench.v` | Testbench |
| `programs/riscvtest.mem` | Test program |

## Running the Simulation

In Vivado, add `src/` as design sources and `tb/testbench.v` as the simulation top, add `programs/riscvtest.mem` as a simulation source, then run behavioral simulation.
