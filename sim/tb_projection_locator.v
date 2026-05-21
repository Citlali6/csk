`timescale 1ns/1ps

module tb_projection_locator;
    reg         clk;
    reg         rst_n;
    reg         pix_valid;
    reg         candidate;
    reg  [10:0] pix_x;
    reg  [10:0] pix_y;
    reg         frame_start;
    reg         frame_end;
    wire        plate_valid;
    wire [10:0] plate_x0, plate_y0, plate_x1, plate_y1;
    wire [15:0] plate_score;

    projection_locator #(
        .IMG_W(800), .IMG_H(600), .COORD_W(11),
        .ROW_THRESHOLD(10), .COL_THRESHOLD(10)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .pix_valid(pix_valid), .candidate(candidate),
        .pix_x(pix_x), .pix_y(pix_y),
        .frame_start(frame_start), .frame_end(frame_end),
        .plate_valid(plate_valid),
        .plate_x0(plate_x0), .plate_y0(plate_y0),
        .plate_x1(plate_x1), .plate_y1(plate_y1),
        .plate_score(plate_score)
    );

    // 10ns clock (100MHz)
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        pix_valid = 0;
        candidate = 0;
        pix_x = 0; pix_y = 0;
        frame_start = 0; frame_end = 0;

        #20 rst_n = 1;
        #20;

        // Frame start
        frame_start = 1;
        #10 frame_start = 0;

        // Drive a rectangle of candidate pixels: x=200..520, y=220..320
        for (pix_y = 0; pix_y < 600; pix_y = pix_y + 1) begin
            for (pix_x = 0; pix_x < 800; pix_x = pix_x + 1) begin
                pix_valid = 1;
                candidate = (pix_x >= 200 && pix_x <= 520 &&
                             pix_y >= 220 && pix_y <= 320);
                #10;
            end
        end

        pix_valid = 0;
        frame_end = 1;
        #10 frame_end = 0;

        // Wait for FSM to finish scanning rows + cols + eval
        // SCAN_ROWS: 600 cycles, SCAN_COLS: 800 cycles, plus overhead
        #20000;

        if (!plate_valid || plate_x0 > 11'd220 || plate_x1 < 11'd500 ||
            plate_y0 > 11'd240 || plate_y1 < 11'd300) begin
            $display("projection locator failed x0=%0d x1=%0d y0=%0d y1=%0d valid=%0d",
                     plate_x0, plate_x1, plate_y0, plate_y1, plate_valid);
            $finish;
        end

        $display("PASS tb_projection_locator");
        $finish;
    end
endmodule
