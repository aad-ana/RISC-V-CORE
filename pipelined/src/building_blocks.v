module adder(
    input  wire [31:0] a, b,
    output wire [31:0] y
);
    assign y = a + b;
endmodule

module flopr #(parameter WIDTH = 8)(
    input  wire             clk, reset,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);
    always @(posedge clk or posedge reset) begin
        if (reset) q <= 0;
        else       q <= d;
    end
endmodule

module flopenr #(parameter WIDTH = 8)(
    input  wire             clk, reset, en,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);
    always @(posedge clk or posedge reset) begin
        if (reset)   q <= 0;
        else if (en) q <= d;
    end
endmodule

module floprc #(parameter WIDTH = 8)(
    input  wire             clk, reset, clear,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);
    always @(posedge clk or posedge reset) begin
        if (reset)      q <= 0;
        else if (clear) q <= 0;
        else            q <= d;
    end
endmodule

module flopenrc #(parameter WIDTH = 8)(
    input  wire             clk, reset, clear, en,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);
    always @(posedge clk or posedge reset) begin
        if (reset)      q <= 0;
        else if (clear) q <= 0;
        else if (en)    q <= d;
    end
endmodule

module mux2 #(parameter WIDTH = 8)(
    input  wire [WIDTH-1:0] d0, d1,
    input  wire             s,
    output wire [WIDTH-1:0] y
);
    assign y = s ? d1 : d0;
endmodule

module mux3 #(parameter WIDTH = 8)(
    input  wire [WIDTH-1:0] d0, d1, d2,
    input  wire [1:0]       s,
    output wire [WIDTH-1:0] y
);
    assign y = s[1] ? d2 : (s[0] ? d1 : d0);
endmodule