module hazard_unit(
    input  wire [4:0] Rs1D, Rs2D,
    input  wire [4:0] Rs1E, Rs2E,
    input  wire [4:0] RdE, RdM, RdW,
    input  wire       PCSrcE,
    input  wire       ResultSrcEb0, // Bit 0 of ResultSrcE (1 when instruction is lw)
    input  wire       RegWriteM, RegWriteW,
    output wire       StallF, StallD,
    output wire       FlushD, FlushE,
    output reg  [1:0] ForwardAE, ForwardBE
);
    wire lwStall;

    // 1. Data Forwarding Logic (Execute Stage)
    always @(*) begin
        // Forward SrcA
        if (((Rs1E == RdM) && RegWriteM) && (Rs1E != 5'd0))
            ForwardAE = 2'b10; // Forward from Memory stage
        else if (((Rs1E == RdW) && RegWriteW) && (Rs1E != 5'd0))
            ForwardAE = 2'b01; // Forward from Writeback stage
        else
            ForwardAE = 2'b00; // Use Register File value

        // Forward SrcB
        if (((Rs2E == RdM) && RegWriteM) && (Rs2E != 5'd0))
            ForwardBE = 2'b10; // Forward from Memory stage
        else if (((Rs2E == RdW) && RegWriteW) && (Rs2E != 5'd0))
            ForwardBE = 2'b01; // Forward from Writeback stage
        else
            ForwardBE = 2'b00; // Use Register File value
    end

    // 2. Load-Use Hazard Stall Logic
    assign lwStall = ResultSrcEb0 && ((Rs1D == RdE) || (Rs2D == RdE)) && (RdE != 5'd0);
    assign StallF  = lwStall;
    assign StallD  = lwStall;

    // 3. Control Hazard Flush Logic (Taken branch/jump in E flushes F and D)
    assign FlushD  = PCSrcE;
    assign FlushE  = lwStall || PCSrcE;
endmodule