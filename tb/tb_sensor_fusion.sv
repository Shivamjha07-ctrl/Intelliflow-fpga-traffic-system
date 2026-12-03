`timescale 1ns/1ps

// Self-checking testbench for weighted sensor fusion scoring
module sensor_fusion_ref (
    input  logic [7:0]  density,
    input  logic [7:0]  wait_time,
    input  logic [7:0]  w_density,
    input  logic [7:0]  w_wait,
    output logic [15:0] score
);
    assign score = (density * w_density) + (wait_time * w_wait);
endmodule

module tb_sensor_fusion;
    logic [7:0]  density, wait_time, w_density, w_wait;
    logic [15:0] score;

    sensor_fusion_ref dut (.*);

    initial begin
        $dumpfile("sim_build/tb_sensor_fusion.vcd");
        $dumpvars(0, tb_sensor_fusion);

        w_density = 8'd4;
        w_wait    = 8'd2;
        density   = 8'd20;
        wait_time = 8'd15;
        #10;
        if (score !== 16'd110)
            $fatal(1, "Expected fusion score 110, got %0d", score);

        density   = 8'd50;
        wait_time = 8'd30;
        #10;
        if (score !== 16'd260)
            $fatal(1, "Expected fusion score 260, got %0d", score);

        $display("[PASS] tb_sensor_fusion verified weighted fusion scores");
        $finish;
    end
endmodule
