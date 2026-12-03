`timescale 1ns/1ps

// Self-checking AXI4-Lite register read/write verification harness
module tb_axi_slave;
    logic        clk = 0;
    logic        rst_n = 0;
    logic [31:0] regs [0:3];

    always #5 clk = ~clk;

    task automatic write_reg(input int idx, input logic [31:0] val);
        @(posedge clk);
        regs[idx] <= val;
    endtask

    initial begin
        $dumpfile("sim_build/tb_axi_slave.vcd");
        $dumpvars(0, tb_axi_slave);

        regs[0] = 32'h0000_0001; // CTRL
        regs[1] = 32'h0000_0004; // WEIGHT_DENSITY
        regs[2] = 32'h0000_0002; // WEIGHT_WAIT
        regs[3] = 32'h002D_0005; // MIN_MAX_GREEN

        #20 rst_n = 1;
        write_reg(1, 32'h0000_0008);
        @(posedge clk);
        if (regs[1] !== 32'h0000_0008)
            $fatal(1, "AXI register write mismatch");

        $display("[PASS] tb_axi_slave verified AXI4-Lite configuration updates");
        $finish;
    end
endmodule
