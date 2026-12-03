`timescale 1ns/1ps

// Reference self-checking testbench for fixed-point EMA filter (alpha = 1/4)
module ema_filter_ref #(
    parameter int WIDTH = 8,
    parameter int SHIFT = 2
)(
    input  logic             clk,
    input  logic             rst_n,
    input  logic             valid_in,
    input  logic [WIDTH-1:0] data_in,
    output logic [WIDTH-1:0] data_out
);
    logic signed [WIDTH+2:0] diff;
    always_comb begin
        diff = $signed({1'b0, data_in}) - $signed({1'b0, data_out});
    end
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            data_out <= '0;
        else if (valid_in)
            data_out <= data_out + (diff >>> SHIFT);
    end
endmodule

module tb_ema_filter;
    logic clk = 0;
    logic rst_n = 0;
    logic valid_in = 0;
    logic [7:0] data_in = 0;
    logic [7:0] data_out;

    always #5 clk = ~clk;

    ema_filter_ref dut (
        .clk(clk), .rst_n(rst_n), .valid_in(valid_in),
        .data_in(data_in), .data_out(data_out)
    );

    initial begin
        $dumpfile("sim_build/tb_ema_filter.vcd");
        $dumpvars(0, tb_ema_filter);

        #20 rst_n = 1;
        valid_in = 1;
        data_in = 8'd100;

        repeat (20) @(posedge clk);
        if (data_out < 8'd95 || data_out > 8'd100) begin
            $fatal(1, "EMA failed to converge to step input 100: got %0d", data_out);
        end
        $display("[PASS] tb_ema_filter converged to %0d for step input 100", data_out);
        $finish;
    end
endmodule
