module controller(
    input  wire [6:0] op,
    input  wire [2:0] funct3,
    input  wire       funct7b5,
    output wire [1:0] ResultSrcD,
    output wire       MemWriteD,
    output wire       BranchD, ALUSrcD,
    output wire       RegWriteD, JumpD,
    output wire [1:0] ImmSrcD,
    output wire [2:0] ALUControlD
);
    wire [1:0] ALUOpD;

    maindec md(
        .op(op),
        .ResultSrc(ResultSrcD),
        .MemWrite(MemWriteD),
        .Branch(BranchD),
        .ALUSrc(ALUSrcD),
        .RegWrite(RegWriteD),
        .Jump(JumpD),
        .ImmSrc(ImmSrcD),
        .ALUOp(ALUOpD)
    );

    aludec ad(
        .opb5(op[5]),
        .funct3(funct3),
        .funct7b5(funct7b5),
        .ALUOp(ALUOpD),
        .ALUControl(ALUControlD)
    );
endmodule