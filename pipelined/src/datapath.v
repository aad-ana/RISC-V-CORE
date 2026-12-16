module datapath(
    input  wire        clk, reset,
    // Control signals from Decode
    input  wire [1:0]  ResultSrcD,
    input  wire        MemWriteD, BranchD, ALUSrcD,
    input  wire        RegWriteD, JumpD,
    input  wire [1:0]  ImmSrcD,
    input  wire [2:0]  ALUControlD,
    // Hazard signals
    input  wire        StallF, StallD, FlushD, FlushE,
    input  wire [1:0]  ForwardAE, ForwardBE,
    // Feedback to Controller & Hazard Unit
    output wire [31:0] InstrD,
    output wire [4:0]  Rs1D, Rs2D, Rs1E, Rs2E,
    output wire [4:0]  RdE, RdM, RdW,
    output wire        PCSrcE, ZeroE,
    output wire [1:0]  ResultSrcE,
    output wire        RegWriteM, MemWriteM,
    output wire        RegWriteW,
    // External Memory Interface
    output wire [31:0] PCF,
    input  wire [31:0] InstrF,
    output wire [31:0] ALUResultM, WriteDataM,
    input  wire [31:0] ReadDataM
);
    // Fetch stage signals
    wire [31:0] PCNextF, PCPlus4F;

    // Decode stage signals
    wire [31:0] PCD, PCPlus4D;
    wire [31:0] RD1D, RD2D, ImmExtD;
    wire [4:0]  RdD;

    // Execute stage signals
    wire        MemWriteE, BranchE, ALUSrcE, RegWriteE, JumpE;
    wire [2:0]  ALUControlE;
    wire [31:0] RD1E, RD2E, PCE, ImmExtE, PCPlus4E;
    wire [31:0] SrcAE, SrcBE, WriteDataE, PCTargetE, ALUResultE;

    // Memory stage signals
    wire [1:0]  ResultSrcM;
    wire [31:0] PCPlus4M;

    // Writeback stage signals
    wire [1:0]  ResultSrcW;
    wire [31:0] ALUResultW, ReadDataW, PCPlus4W, ResultW;

    // =========================================================================
    // 1. FETCH STAGE (F)
    // =========================================================================
    mux2 #(32)  pcmux(.d0(PCPlus4F), .d1(PCTargetE), .s(PCSrcE), .y(PCNextF));
    flopenr #(32) pcreg(.clk(clk), .reset(reset), .en(~StallF), .d(PCNextF), .q(PCF));
    adder       pcadd4(.a(PCF), .b(32'd4), .y(PCPlus4F));

    // IF/ID Pipeline Register (with StallD and FlushD)
    flopenrc #(96) regFD(
        .clk(clk), .reset(reset), .clear(FlushD), .en(~StallD),
        .d({InstrF, PCF, PCPlus4F}),
        .q({InstrD, PCD, PCPlus4D})
    );

    // =========================================================================
    // 2. DECODE STAGE (D)
    // =========================================================================
    assign Rs1D = InstrD[19:15];
    assign Rs2D = InstrD[24:20];
    assign RdD  = InstrD[11:7];

    regfile rf(
        .clk(clk),
        .we3(RegWriteW),
        .a1(Rs1D), .a2(Rs2D), .a3(RdW),
        .wd3(ResultW),
        .rd1(RD1D), .rd2(RD2D)
    );

    extend ext(.instr(InstrD[31:7]), .immsrc(ImmSrcD), .immext(ImmExtD));

    // ID/EX Pipeline Register (with FlushE)
    floprc #(185) regDE(
        .clk(clk), .reset(reset), .clear(FlushE),
        .d({RegWriteD, ResultSrcD, MemWriteD, JumpD, BranchD, ALUControlD, ALUSrcD,
            RD1D, RD2D, PCD, Rs1D, Rs2D, RdD, ImmExtD, PCPlus4D}),
        .q({RegWriteE, ResultSrcE, MemWriteE, JumpE, BranchE, ALUControlE, ALUSrcE,
            RD1E, RD2E, PCE, Rs1E, Rs2E, RdE, ImmExtE, PCPlus4E})
    );

    // =========================================================================
    // 3. EXECUTE STAGE (E)
    // =========================================================================
    // Forwarding MUXes (00: RegFile, 01: Writeback ResultW, 10: Memory ALUResultM)
    mux3 #(32) forwardAmux(
        .d0(RD1E), .d1(ResultW), .d2(ALUResultM),
        .s(ForwardAE), .y(SrcAE)
    );
    mux3 #(32) forwardBmux(
        .d0(RD2E), .d1(ResultW), .d2(ALUResultM),
        .s(ForwardBE), .y(WriteDataE)
    );

    mux2 #(32) srcbmux(.d0(WriteDataE), .d1(ImmExtE), .s(ALUSrcE), .y(SrcBE));

    alu alu_unit(
        .a(SrcAE), .b(SrcBE),
        .alucontrol(ALUControlE),
        .result(ALUResultE), .zero(ZeroE)
    );

    adder pcaddbranch(.a(PCE), .b(ImmExtE), .y(PCTargetE));

    // Branch / Jump decision happens in Execute stage
    assign PCSrcE = (BranchE & ZeroE) | JumpE;

    // EX/MEM Pipeline Register
    flopr #(105) regEM(
        .clk(clk), .reset(reset),
        .d({RegWriteE, ResultSrcE, MemWriteE, ALUResultE, WriteDataE, RdE, PCPlus4E}),
        .q({RegWriteM, ResultSrcM, MemWriteM, ALUResultM, WriteDataM, RdM, PCPlus4M})
    );

    // =========================================================================
    // 4. MEMORY STAGE (M) -> (External dmem sits between M and W)
    // =========================================================================
    // MEM/WB Pipeline Register
    flopr #(104) regMW(
        .clk(clk), .reset(reset),
        .d({RegWriteM, ResultSrcM, ALUResultM, ReadDataM, RdM, PCPlus4M}),
        .q({RegWriteW, ResultSrcW, ALUResultW, ReadDataW, RdW, PCPlus4W})
    );

    // =========================================================================
    // 5. WRITEBACK STAGE (W)
    // =========================================================================
    mux3 #(32) resultmux(
        .d0(ALUResultW), .d1(ReadDataW), .d2(PCPlus4W),
        .s(ResultSrcW), .y(ResultW)
    );
endmodule