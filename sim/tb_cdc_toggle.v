`timescale 1ns/1ps
module tb_cdc_toggle;
    reg s_clk, s_rst, s_valid;
    reg [7:0] s_data;
    reg d_clk, d_rst;
    wire d_valid;
    wire [7:0] d_data;
    reg pulse_seen; // latch to catch 1-cycle dst_valid pulse

    cdc_toggle #(.DW(8)) dut (.src_clk(s_clk),.src_rst_n(s_rst),.src_valid(s_valid),.src_data(s_data),
        .dst_clk(d_clk),.dst_rst_n(d_rst),.dst_valid(d_valid),.dst_data(d_data));

    always #12 s_clk=~s_clk; // ~42MHz
    always #25 d_clk=~d_clk; // 20MHz VGA-like
    always @(posedge d_clk or negedge d_rst) if(!d_rst) pulse_seen<=0; else if(d_valid) pulse_seen<=1;

    task send_pulse;
        input [7:0] val;
        begin
            @(negedge s_clk);
            s_data = val;
            s_valid = 1;
            @(negedge s_clk);
            s_valid = 0;
        end
    endtask

    initial begin
        s_clk=0;s_rst=0;s_valid=0;s_data=0; d_clk=0;d_rst=0;
        #200 s_rst=1; d_rst=1;
        #200; // let both domains stabilize

        // Debug: check initial state
        $display("DBG: src_toggle=%b dst_sync=%b dst_valid=%b",
            dut.src_toggle, dut.dst_toggle_sync, d_valid);

        // Test 1: single pulse → dst_valid
        send_pulse(8'hA5);
        $display("DBG after pulse: src_toggle=%b src_shadow=%h",
            dut.src_toggle, dut.src_shadow);
        repeat(100) @(negedge d_clk);
        $display("DBG after wait: dst_sync=%b dst_prev=%b dst_valid=%b dst_data=%h",
            dut.dst_toggle_sync, dut.dst_toggle_prev, d_valid, d_data);
        if(!pulse_seen) begin $display("FAIL: no dst_valid after pulse"); $finish; end
        if(d_data!==8'hA5) begin $display("FAIL: wrong data %h",d_data); $finish; end
        pulse_seen <= 0;
        $display("  single pulse: data=%h OK", d_data);

        // Test 2: second pulse
        send_pulse(8'h3C);
        repeat(100) @(negedge d_clk);
        if(!pulse_seen) begin $display("FAIL: no dst_valid for second pulse"); $finish; end
        if(d_data!==8'h3C) begin $display("FAIL: second pulse data %h",d_data); $finish; end
        $display("  second pulse: data=%h OK", d_data);

        $display("PASS tb_cdc_toggle"); $finish;
    end
endmodule
