`timescale 1ns/1ps

module tb_rgb565_to_gray;
    reg  [15:0] rgb565;
    wire [7:0]  gray;

    rgb565_to_gray dut (
        .rgb565(rgb565),
        .gray(gray)
    );

    initial begin
        rgb565 = 16'h0000; #1;
        if (gray !== 8'd0) begin
            $display("black failed gray=%0d", gray);
            $finish;
        end

        rgb565 = 16'hffff; #1;
        if (gray < 8'd200) begin
            $display("white failed gray=%0d", gray);
            $finish;
        end

        rgb565 = 16'h07e0; #1;
        if (gray < 8'd110 || gray > 8'd170) begin
            $display("green failed gray=%0d", gray);
            $finish;
        end

        $display("PASS tb_rgb565_to_gray");
        $finish;
    end
endmodule
