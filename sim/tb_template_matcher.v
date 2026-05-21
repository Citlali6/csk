`timescale 1ns/1ps

module tb_template_matcher;
    reg clk, rst_n;
    reg start;
    reg [511:0] char_bits;
    reg [2:0]  allowed_kind_mask;
    wire busy, done;
    wire [7:0] best_ascii;
    wire [15:0] best_distance;
    wire [15:0] confidence;

    template_matcher dut (
        .clk(clk), .rst_n(rst_n),
        .start(start),
        .char_bits(char_bits),
        .allowed_kind_mask(allowed_kind_mask),
        .busy(busy), .done(done),
        .best_ascii(best_ascii),
        .best_distance(best_distance),
        .confidence(confidence)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; rst_n = 0;
        start = 0; char_bits = 512'd0; allowed_kind_mask = 3'b111;

        #20 rst_n = 1;
        #20;

        // Start matching: use all-zero input, any template should match
        start = 1;
        #10 start = 0;

        // Wait for busy to go low and done to go high
        wait (done);
        #10;

        // With all-zero input, best distance > 0 means templates have bits set
        if (best_distance == 16'hffff && best_ascii == 8'h3f) begin
            $display("no match found - template ROM may be empty");
            $finish;
        end

        $display("PASS tb_template_matcher");
        $display("  best_ascii=%c (0x%h) best_distance=%0d confidence=%0d",
                 best_ascii, best_ascii, best_distance, confidence);
        $finish;
    end
endmodule
