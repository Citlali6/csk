module roi_tracker (
    input  wire clk, rst_n,
    input  wire plate_update,        // single-cycle pulse per frame detection
    input  wire plate_valid,
    input  wire [10:0] plate_x0, plate_y0, plate_x1, plate_y1,
    output reg  roi_valid,           // LEVEL: high during entire next frame
    output reg  [10:0] roi_x0, roi_y0, roi_x1, roi_y1
);
    // Frame-based event model per Codex P0-2:
    // - stable_cnt increments ONLY on plate_update pulses (once per frame)
    // - miss_cnt increments ONLY on frame ticks without detection
    // - roi_valid is a LEVEL that stays high across the next frame
    reg [2:0]  stable_cnt;
    reg [2:0]  miss_cnt;
    reg        was_stable;

    // For center-matching between consecutive detections
    reg [10:0] prev_cx, prev_cy;
    wire [10:0] cur_cx = (plate_x0 + plate_x1) >> 1;
    wire [10:0] cur_cy = (plate_y0 + plate_y1) >> 1;
    wire center_match = (cur_cx > prev_cx ? cur_cx - prev_cx : prev_cx - cur_cx) <= 11'd20
                     && (cur_cy > prev_cy ? cur_cy - prev_cy : prev_cy - cur_cy) <= 11'd15;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            roi_valid <= 1'b0;
            roi_x0 <= 0; roi_y0 <= 0; roi_x1 <= 0; roi_y1 <= 0;
            stable_cnt <= 0; miss_cnt <= 0; was_stable <= 0;
            prev_cx <= 0; prev_cy <= 0;
        end else begin
            if (plate_update) begin
                if (plate_valid) begin
                    if (!was_stable) begin
                        if (stable_cnt == 0 || center_match) begin
                            stable_cnt <= stable_cnt + 1;
                            prev_cx <= cur_cx; prev_cy <= cur_cy;
                            if (stable_cnt == 2) begin  // 3rd consecutive detection
                                was_stable <= 1;
                                roi_valid <= 1'b1;
                                roi_x0 <= plate_x0; roi_y0 <= plate_y0;
                                roi_x1 <= plate_x1; roi_y1 <= plate_y1;
                                miss_cnt <= 0;
                            end
                        end else begin
                            stable_cnt <= 1;
                            prev_cx <= cur_cx; prev_cy <= cur_cy;
                        end
                    end else begin
                        // Already stable: update with EMA smoothing on match
                        if (center_match) begin
                            miss_cnt <= 0;
                            roi_x0 <= (roi_x0 + roi_x0 + roi_x0 + plate_x0) >> 2;
                            roi_y0 <= (roi_y0 + roi_y0 + roi_y0 + plate_y0) >> 2;
                            roi_x1 <= (roi_x1 + roi_x1 + roi_x1 + plate_x1) >> 2;
                            roi_y1 <= (roi_y1 + roi_y1 + roi_y1 + plate_y1) >> 2;
                        end else begin
                            miss_cnt <= miss_cnt + 1;
                            if (miss_cnt == 4) begin  // 5 consecutive misses
                                was_stable <= 0;
                                roi_valid <= 1'b0;
                                stable_cnt <= 0;
                                miss_cnt <= 0;
                            end
                        end
                    end
                end else begin  // plate_update but !plate_valid
                    if (was_stable) begin
                        miss_cnt <= miss_cnt + 1;
                        if (miss_cnt == 4) begin
                            was_stable <= 0;
                            roi_valid <= 1'b0;
                            stable_cnt <= 0;
                            miss_cnt <= 0;
                        end
                    end else begin
                        stable_cnt <= 0;
                    end
                end
            end
        end
    end
endmodule
