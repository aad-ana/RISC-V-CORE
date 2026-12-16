`timescale 1ns / 1ps

module testbench;
    reg clk = 0, reset = 1;
    always #5 clk = ~clk; // 100 MHz (10 ns period)

    // Top-level DUT ports
    wire [31:0] WriteData, DataAdr;
    wire        MemWrite;

    // Exact waveform parameters from your reference testbench
    wire [31:0] pc;
    wire [4:0]  wb_rd;
    wire        stall, flush, forward;

    // Instantiate your existing top module
    top dut (
        .clk(clk),
        .reset(reset),
        .WriteData(WriteData),
        .DataAdr(DataAdr),
        .MemWrite(MemWrite)
    );

    // Map internal pipeline signals to the exact waveform wire names
    assign pc      = dut.rvpipelined.dp.PCF;
    assign wb_rd   = dut.rvpipelined.dp.RegWriteW ? dut.rvpipelined.dp.RdW : 5'd0;
    assign stall   = dut.rvpipelined.hu.StallF | dut.rvpipelined.hu.StallD;
    assign flush   = dut.rvpipelined.hu.FlushD | dut.rvpipelined.hu.FlushE;
    assign forward = (dut.rvpipelined.hu.ForwardAE != 2'b00) | (dut.rvpipelined.hu.ForwardBE != 2'b00);

    integer errors = 0, cycles = 0, stalls = 0, flushes = 0;

    // Log every register and memory write
    always @(posedge clk) if (!reset) begin
        cycles = cycles + 1;
        if (stall) stalls  = stalls + 1;
        if (flush) flushes = flushes + 1;
        if (wb_rd != 0)
            $display("cycle %3d : x%0d <= %0d", cycles, wb_rd, $signed(dut.rvpipelined.dp.ResultW));
        if (MemWrite)
            $display("cycle %3d : mem[%0d] <= %0d", cycles, DataAdr[7:2], $signed(WriteData));
    end

    // Task to verify architectural register values in regfile
    task check_reg(input [4:0] r, input [31:0] expected);
        reg [31:0] actual;
        begin
            actual = (r == 5'd0) ? 32'd0 : dut.rvpipelined.dp.rf.rf[r];
            if (actual !== expected) begin
                $display("FAIL: x%0d = %h (%0d), expected %h (%0d)", r, actual, $signed(actual), expected, $signed(expected));
                errors = errors + 1;
            end
        end
    endtask

    // Task to verify word-addressed Data Memory contents (dmem.RAM)
    task check_mem(input [5:0] a, input [31:0] expected);
        if (dut.dmem_unit.RAM[a] !== expected) begin
            $display("FAIL: mem[%0d] = %h (%0d), expected %h (%0d)", a, dut.dmem_unit.RAM[a], $signed(dut.dmem_unit.RAM[a]), expected, $signed(expected));
            errors = errors + 1;
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        @(negedge clk) reset = 0;

        // Run enough cycles for the 25-instruction program + 3-iteration loop to reach jal x0,0
        repeat (60) @(posedge clk);
        #1;

        // Verify registers modified by your 25-instruction program
        check_reg(0, 0);        // x0 hardwired 0
        check_reg(1, 5);        // 0x00: addi x1, x0, 5
        check_reg(2, 10);       // 0x04: addi x2, x0, 10
        check_reg(3, 15);       // 0x08: add  x3, x1, x2
        check_reg(4, 5);        // 0x0C: sub  x4, x3, x2
        check_reg(5, 15);       // 0x14: lw   x5, 0(x0)
        check_reg(6, 20);       // 0x18: add  x6, x5, x1
        check_reg(8, 1);        // 0x30: addi x8, x0, 1 (executed because 0x2C beq not taken)
        check_reg(9, 32'h38);   // 0x34: jal  x9, +12 saves return PC (0x34 + 4 = 0x38)
        check_reg(11, 42);      // 0x40: addi x11, x0, 42
        check_reg(12, 84);      // 0x58: add  x12, x11, x11
        check_reg(15, 0);       // 0x44-0x50: loop decrements x15 from 3 -> 0

        // Verify word-addressed Data Memory (byte addresses 0, 4, 8, 12 -> word indices 0, 1, 2, 3)
        check_mem(0, 15);       // 0x10: sw x3, 0(x0)
        check_mem(1, 20);       // 0x1C: sw x6, 4(x0)
        check_mem(2, 42);       // 0x54: sw x11, 8(x0)
        check_mem(3, 84);       // 0x5C: sw x12, 12(x0)

        // Verify load-use stall count (1 stall at lw x5 -> add x6)
        if (stalls !== 1) begin
            $display("FAIL: %0d load-use stalls, expected 1", stalls);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("\n*** ALL TESTS PASSED ***  (stalls = %0d, flushes = %0d)", stalls, flushes);
        else
            $display("\n*** %0d TEST(S) FAILED ***", errors);

        $finish;
    end
endmodule