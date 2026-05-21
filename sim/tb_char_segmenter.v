`timescale 1ns/1ps

module tb_char_segmenter;
    reg clk, rst_n;
    reg pix_valid, binary, in_roi;
    reg [10:0] pix_x, pix_y;
    reg frame_end;
    reg roi_valid;
    reg [10:0] roi_x0, roi_y0, roi_x1, roi_y1;
    wire chars_valid;
    wire [10:0] char0_x0, char0_x1, char1_x0, char1_x1, char2_x0, char2_x1;
    wire [10:0] char3_x0, char3_x1, char4_x0, char4_x1, char5_x0, char5_x1;
    wire [10:0] char6_x0, char6_x1;
    wire [10:0] char_y0, char_y1;

    char_segmenter dut (
        .clk(clk), .rst_n(rst_n),
        .pix_valid(pix_valid), .binary(binary), .in_roi(in_roi),
        .pix_x(pix_x), .pix_y(pix_y),
        .frame_end(frame_end),
        .roi_valid(roi_valid),
        .roi_x0(roi_x0), .roi_y0(roi_y0),
        .roi_x1(roi_x1), .roi_y1(roi_y1),
        .chars_valid(chars_valid),
        .char0_x0(char0_x0), .char0_x1(char0_x1),
        .char1_x0(char1_x0), .char1_x1(char1_x1),
        .char2_x0(char2_x0), .char2_x1(char2_x1),
        .char3_x0(char3_x0), .char3_x1(char3_x1),
        .char4_x0(char4_x0), .char4_x1(char4_x1),
        .char5_x0(char5_x0), .char5_x1(char5_x1),
        .char6_x0(char6_x0), .char6_x1(char6_x1),
        .char_y0(char_y0), .char_y1(char_y1)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; rst_n = 0;
        pix_valid = 0; binary = 0; in_roi = 0;
        pix_x = 0; pix_y = 0; frame_end = 0;
        roi_valid = 0;
        roi_x0 = 0; roi_y0 = 0; roi_x1 = 0; roi_y1 = 0;

        #20 rst_n = 1;
        #20;

        roi_valid = 1;
        roi_x0 = 100; roi_y0 = 200;
        roi_x1 = 449; roi_y1 = 299;

        #20 frame_end = 1;
        #10 frame_end = 0;
        #20;

        if (!chars_valid) begin
            $display("chars_valid failed");
            $finish;
        end

        if (char0_x0 < 11'd100 || char6_x1 > 11'd449) begin
            $display("char boxes outside roi: x0[0]=%0d x1[6]=%0d", char0_x0, char6_x1);
            $finish;
        end

        if (char1_x0 <= char0_x1 || char2_x0 <= char1_x1) begin
            $display("char boxes overlap or out of order");
            $finish;
        end

        $display("PASS tb_char_segmenter");
        $display("  char0: %0d-%0d  char1: %0d-%0d  char2: %0d-%0d",
                 char0_x0, char0_x1, char1_x0, char1_x1, char2_x0, char2_x1);
        $display("  char3: %0d-%0d  char4: %0d-%0d  char5: %0d-%0d  char6: %0d-%0d",
                 char3_x0, char3_x1, char4_x0, char4_x1, char5_x0, char5_x1, char6_x0, char6_x1);
        $finish;
    end
endmodule
