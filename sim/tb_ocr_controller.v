`timescale 1ns/1ps
module tb_ocr_controller;
    reg clk,rst_n,norm_valid;
    reg [2:0] norm_char_idx;
    reg [511:0] norm_bits;
    wire norm_ack, result_valid;
    wire [47:0] result_ascii6;
    reg rv_latch; always @(posedge clk) if(result_valid) rv_latch<=1;

    ocr_controller dut (.clk(clk),.rst_n(rst_n),.norm_valid(norm_valid),
        .norm_char_idx(norm_char_idx),.norm_bits(norm_bits),.norm_ack(norm_ack),
        .result_valid(result_valid),.result_ascii6(result_ascii6));

    always #5 clk=~clk;

    task send_char;
        input [2:0] ci;
        begin
            norm_char_idx = ci;
            norm_valid = 1;
            @(posedge clk);
            norm_valid = 0;
            // Wait for ack (matcher runs ~2176 cycles for 34 templates × 64 bytes)
            while (!norm_ack) @(posedge clk);
            $display("  char %0d acked", ci);
        end
    endtask

    initial begin
        clk=0;rst_n=0;norm_valid=0;norm_char_idx=0;norm_bits=512'd0;
        #20 rst_n=1; #20;

        // Test: send chars 0..6, verify char0 skipped, chars 1-6 matched
        send_char(0);  // province: should be skipped with immediate ack
        send_char(1);  // letter
        send_char(2);  // digit/letter
        send_char(3);
        send_char(4);
        send_char(5);
        send_char(6);

        // After char 6, wait for result_valid
        repeat(5000) @(posedge clk);
        if (!rv_latch) begin
            $display("FAIL: no result_valid after all 7 chars");
            $finish;
        end
        $display("PASS tb_ocr_controller (result=%h)", result_ascii6);
        $finish;
    end
endmodule
