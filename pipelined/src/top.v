module top(
    input  wire        clk, reset,
    output wire [31:0] WriteData, DataAdr,
    output wire        MemWrite
);
    wire [31:0] PC, Instr, ReadData;

    riscv_pipelined rvpipelined(
        .clk(clk),
        .reset(reset),
        .PC(PC),
        .Instr(Instr),
        .MemWrite(MemWrite),
        .ALUResult(DataAdr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    imem imem_unit(
        .a(PC),
        .rd(Instr)
    );

    dmem dmem_unit(
        .clk(clk),
        .we(MemWrite),
        .a(DataAdr),
        .wd(WriteData),
        .rd(ReadData)
    );
endmodule