`timescale 1ns/1ps

module tb_sobel_edge;
    reg  [7:0] p00, p01, p02;
    reg  [7:0] p10, p11, p12;
    reg  [7:0] p20, p21, p22;
    reg  [7:0] threshold;
    wire       edge_det;
    wire [10:0] strength;

    sobel_edge dut (
        .p00(p00), .p01(p01), .p02(p02),
        .p10(p10), .p11(p11), .p12(p12),
        .p20(p20), .p21(p21), .p22(p22),
        .threshold(threshold),
        .edge_det(edge_det),
        .strength(strength)
    );

    initial begin
        threshold = 8'd40;
        // sharp vertical edge
        p00=8'd10; p01=8'd10; p02=8'd200;
        p10=8'd10; p11=8'd10; p12=8'd200;
        p20=8'd10; p21=8'd10; p22=8'd200;
        #1;
        if (!edge_det) begin
            $display("vertical edge failed strength=%0d", strength);
            $finish;
        end

        // flat field - no edge
        p00=8'd50; p01=8'd50; p02=8'd50;
        p10=8'd50; p11=8'd50; p12=8'd50;
        p20=8'd50; p21=8'd50; p22=8'd50;
        #1;
        if (edge_det) begin
            $display("flat field failed strength=%0d", strength);
            $finish;
        end

        $display("PASS tb_sobel_edge");
        $finish;
    end
endmodule
