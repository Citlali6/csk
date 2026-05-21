module roi_tracker (
    input  wire clk,
    input  wire rst_n,
    input  wire plate_valid,
    input  wire [10:0] plate_x0,
    input  wire [10:0] plate_y0,
    input  wire [10:0] plate_x1,
    input  wire [10:0] plate_y1,
    output reg  stable_valid,
    output reg  [10:0] roi_x0,
    output reg  [10:0] roi_y0,
    output reg  [10:0] roi_x1,
    output reg  [10:0] roi_y1
);
    reg [2:0] stable_cnt;
    reg [2:0] miss_cnt;
    reg [10:0] prev_cx, prev_cy;

    wire [10:0] cur_cx = (plate_x0 + plate_x1) >> 1;
    wire [10:0] cur_cy = (plate_y0 + plate_y1) >> 1;

    wire center_match = (cur_cx > prev_cx ? cur_cx - prev_cx : prev_cx - cur_cx) <= 11'd20
                     && (cur_cy > prev_cy ? cur_cy - prev_cy : prev_cy - cur_cy) <= 11'd15;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            stable_valid <= 1'b0;
            roi_x0 <= 0; roi_y0 <= 0;
            roi_x1 <= 0; roi_y1 <= 0;
            stable_cnt <= 0;
            miss_cnt <= 0;
            prev_cx <= 0; prev_cy <= 0;
        end else begin
            if (plate_valid) begin
                if (!stable_valid) begin
                    if (center_match || stable_cnt == 0) begin
                        stable_cnt <= stable_cnt + 1;
                        prev_cx <= cur_cx;
                        prev_cy <= cur_cy;
                        if (stable_cnt == 2) begin
                            stable_valid <= 1'b1;
                            roi_x0 <= plate_x0;
                            roi_y0 <= plate_y0;
                            roi_x1 <= plate_x1;
                            roi_y1 <= plate_y1;
                        end
                    end else begin
                        stable_cnt <= 1;
                        prev_cx <= cur_cx;
                        prev_cy <= cur_cy;
                    end
                end else begin
                    if (center_match) begin
                        miss_cnt <= 0;
                        // EMA smoothing: roi_next = (roi_prev*3 + plate_current)/4
                        roi_x0 <= (roi_x0 + roi_x0 + roi_x0 + plate_x0) >> 2;
                        roi_y0 <= (roi_y0 + roi_y0 + roi_y0 + plate_y0) >> 2;
                        roi_x1 <= (roi_x1 + roi_x1 + roi_x1 + plate_x1) >> 2;
                        roi_y1 <= (roi_y1 + roi_y1 + roi_y1 + plate_y1) >> 2;
                    end else begin
                        miss_cnt <= miss_cnt + 1;
                        if (miss_cnt == 4) begin
                            stable_valid <= 1'b0;
                            stable_cnt <= 0;
                            miss_cnt <= 0;
                        end
                    end
                end
            end else begin
                if (stable_valid) begin
                    miss_cnt <= miss_cnt + 1;
                    if (miss_cnt == 4) begin
                        stable_valid <= 1'b0;
                        stable_cnt <= 0;
                        miss_cnt <= 0;
                    end
                end
            end
        end
    end
endmodule
