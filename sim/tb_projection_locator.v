`timescale 1ns/1ps

module tb_projection_locator;
    reg clk, rst_n;
    reg pix_valid, candidate;
    reg [10:0] pix_x, pix_y;
    reg frame_start, frame_end;
    wire plate_valid, plate_update;
    wire [10:0] plate_x0, plate_y0, plate_x1, plate_y1;
    wire [15:0] plate_score;

    projection_locator #(.IMG_W(800),.IMG_H(600),.COORD_W(11),.ROW_THRESHOLD(10),.COL_THRESHOLD(5))
    dut (.clk(clk),.rst_n(rst_n),.pix_valid(pix_valid),.candidate(candidate),
        .pix_x(pix_x),.pix_y(pix_y),.frame_start(frame_start),.frame_end(frame_end),
        .plate_valid(plate_valid),.plate_update(plate_update),.plate_x0(plate_x0),.plate_y0(plate_y0),
        .plate_x1(plate_x1),.plate_y1(plate_y1),.plate_score(plate_score));

    always #5 clk = ~clk;

    // Initialize col_cnt to 0 (FPGA config does this, but sim needs explicit init)
    integer init_i;
    initial begin
        for (init_i=0; init_i<400; init_i=init_i+1) dut.col_cnt[init_i] = 10'd0;
    end

    initial begin
        clk=0; rst_n=0; pix_valid=0; candidate=0; pix_x=0; pix_y=0;
        frame_start=0; frame_end=0;
        #20 rst_n=1; #20;

        frame_start=1; #10 frame_start=0;

        // Drive rectangle: x=200..520, y=220..320 (candidate pixels)
        // In 400-bin mode: col_bin = pix_x[10:1] → bins 100..260
        for (pix_y=0; pix_y<600; pix_y=pix_y+1) begin
            for (pix_x=0; pix_x<800; pix_x=pix_x+1) begin
                pix_valid=1;
                candidate = (pix_x>=200 && pix_x<=520 && pix_y>=220 && pix_y<=320);
                #10;
            end
        end
        pix_valid=0;
        frame_end=1; #10 frame_end=0;

        // Wait: SCAN(400) + EVAL + CLEAR(400) + DONE
        #12000;

        // Debug: check col_cnt values at key bins
        $display("col_cnt[50]=%0d [100]=%0d [150]=%0d [200]=%0d [250]=%0d [300]=%0d",
            dut.col_cnt[50], dut.col_cnt[100], dut.col_cnt[150],
            dut.col_cnt[200], dut.col_cnt[250], dut.col_cnt[300]);
        $display("row best: bs=%0d be=%0d ba=%0d", dut.bs, dut.be, dut.ba);
        $display("col best: bcs=%0d bce=%0d bca=%0d", dut.bcs, dut.bce, dut.bca);
        $display("scan_idx=%0d state=%0d", dut.scan_idx, dut.st);

        // With col bins at half resolution, plate_x0 ≈ 200, plate_x1 ≈ 520
        // Accept tolerance: x0≤220, x1≥500, y0≤240, y1≥300
        if (!plate_valid) begin
            $display("FAIL: plate_valid=0 (expected 1)");
            $display("  x0=%0d x1=%0d y0=%0d y1=%0d", plate_x0,plate_x1,plate_y0,plate_y1);
            $finish;
        end
        if (plate_x0>220 || plate_x1<500 || plate_y0>240 || plate_y1<300) begin
            $display("FAIL: plate box out of range x0=%0d x1=%0d y0=%0d y1=%0d",
                     plate_x0,plate_x1,plate_y0,plate_y1);
            $finish;
        end
        $display("PASS tb_projection_locator (x0=%0d x1=%0d y0=%0d y1=%0d score=%0d)",
                 plate_x0,plate_x1,plate_y0,plate_y1,plate_score);
        $finish;
    end
endmodule
