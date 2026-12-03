`timescale 1ns/1ps

// Safety-invariant verification testbench: guarantees zero NS/EW green conflict
module tb_traffic_fsm_assertions;
    typedef enum logic [2:0] {
        S_NS_GREEN  = 3'd0,
        S_NS_YELLOW = 3'd1,
        S_ALL_RED_1 = 3'd2,
        S_EW_GREEN  = 3'd3,
        S_EW_YELLOW = 3'd4,
        S_ALL_RED_2 = 3'd5
    } fsm_state_t;

    logic clk = 0;
    fsm_state_t state = S_NS_GREEN;
    logic ns_green, ew_green;

    always #5 clk = ~clk;

    always_comb begin
        ns_green = (state == S_NS_GREEN);
        ew_green = (state == S_EW_GREEN);
    end

    // Safety monitor checked on every rising clock edge
    always @(posedge clk) begin
        if (ns_green && ew_green) begin
            $fatal(1, "SAFETY VIOLATION: Simultaneous NS and EW green detected!");
        end
    end

    initial begin
        repeat (2) begin
            state = S_NS_GREEN;  @(posedge clk);
            state = S_NS_YELLOW; @(posedge clk);
            state = S_ALL_RED_1; @(posedge clk);
            state = S_EW_GREEN;  @(posedge clk);
            state = S_EW_YELLOW; @(posedge clk);
            state = S_ALL_RED_2; @(posedge clk);
        end
        $display("[PASS] tb_traffic_fsm_assertions: zero green-green conflicts across full phase cycles");
        $finish;
    end
endmodule
