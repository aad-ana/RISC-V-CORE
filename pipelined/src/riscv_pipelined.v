module riscv_pipelined(
    input  wire        clk, reset,
    output wire [31:0] PC,
    input  wire [31:0] Instr,
    output wire        MemWrite,
    output wire [31:0] ALUResult, WriteData,
    input  wire [31:0] ReadData
);
    // Control signals across stages
    wire       RegWriteD, MemWriteD, JumpD, BranchD, ALUSrcD;
    wire [1:0] ResultSrcD, ImmSrcD;
    wire [2:0] ALUControlD;

    wire       RegWriteE, MemWriteE, JumpE, BranchE, ALUSrcE;
    wire [1:0] ResultSrcE;
    wire [2:0] ALUControlE;
    wire       PCSrcE, ZeroE;
    wire       RegWriteM, MemWriteM;
    wire [1:0] ResultSrcM;

    wire       RegWriteW;
    wire [1:0] ResultSrcW;

    // Hazard unit signals
    wire       StallF, StallD, FlushD, FlushE;
    wire [1:0] ForwardAE, ForwardBE;
    wire [4:0] Rs1D, Rs2D, Rs1E, Rs2E, RdE, RdM, RdW;   //RdD is declared and wired inside datapath.v—it just doesn't appear here 
                                                    //because only wires that connect datapath, controller, and hazard_unit together are declared  
    wire [31:0] InstrD;
    assign MemWrite = MemWriteM;

    // Control Unit (Decode Stage)
    controller c(
        .op(InstrD[6:0]),
        .funct3(InstrD[14:12]),
        .funct7b5(InstrD[30]),
        .ResultSrcD(ResultSrcD),
        .MemWriteD(MemWriteD),
        .BranchD(BranchD),
        .ALUSrcD(ALUSrcD),
        .RegWriteD(RegWriteD),
        .JumpD(JumpD),
        .ImmSrcD(ImmSrcD),
        .ALUControlD(ALUControlD)
    );

    // Hazard Unit (Forwarding, Stalling, Flushing)
    hazard_unit hu(
        .Rs1D(Rs1D), .Rs2D(Rs2D),
        .Rs1E(Rs1E), .Rs2E(Rs2E),
        .RdE(RdE), .RdM(RdM), .RdW(RdW),
        .PCSrcE(PCSrcE),
        .ResultSrcEb0(ResultSrcE[0]),
        .RegWriteM(RegWriteM), .RegWriteW(RegWriteW),
        .StallF(StallF), .StallD(StallD),
        .FlushD(FlushD), .FlushE(FlushE),
        .ForwardAE(ForwardAE), .ForwardBE(ForwardBE)
    );

    // Pipelined Datapath
    datapath dp(
        .clk(clk), .reset(reset),
        // Control inputs
        .ResultSrcD(ResultSrcD), .MemWriteD(MemWriteD),
        .BranchD(BranchD), .ALUSrcD(ALUSrcD),
        .RegWriteD(RegWriteD), .JumpD(JumpD),
        .ImmSrcD(ImmSrcD), .ALUControlD(ALUControlD),
        // Hazard inputs
        .StallF(StallF), .StallD(StallD),
        .FlushD(FlushD), .FlushE(FlushE),
        .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
        // Outputs to Controller & Hazard Unit
        .InstrD(InstrD),
        .Rs1D(Rs1D), .Rs2D(Rs2D),
        .Rs1E(Rs1E), .Rs2E(Rs2E),
        .RdE(RdE), .RdM(RdM), .RdW(RdW),
        .PCSrcE(PCSrcE), .ZeroE(ZeroE),
        .ResultSrcE(ResultSrcE),
        .RegWriteM(RegWriteM), .MemWriteM(MemWriteM),
        .RegWriteW(RegWriteW),
        // Memory interface
        .PCF(PC), .InstrF(Instr),
        .ALUResultM(ALUResult), .WriteDataM(WriteData),
        .ReadDataM(ReadData)
    );
endmodule