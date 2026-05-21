module projection_locator #(
    parameter IMG_W = 800,
    parameter IMG_H = 600,
    parameter COORD_W = 11,
    parameter ROW_THRESHOLD = 80,
    parameter COL_THRESHOLD = 20
) (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire candidate,
    input  wire [COORD_W-1:0] pix_x,
    input  wire [COORD_W-1:0] pix_y,
    input  wire frame_start,
    input  wire frame_end,
    output reg  plate_valid,
    output reg  [COORD_W-1:0] plate_x0,
    output reg  [COORD_W-1:0] plate_y0,
    output reg  [COORD_W-1:0] plate_x1,
    output reg  [COORD_W-1:0] plate_y1,
    output reg  [15:0] plate_score
);
    localparam ST_IDLE      = 3'd0;
    localparam ST_CLEAR_ROW = 3'd1;
    localparam ST_CLEAR_COL = 3'd2;
    localparam ST_ACCUM     = 3'd3;
    localparam ST_SCAN_ROWS = 3'd4;
    localparam ST_SCAN_COLS = 3'd5;
    localparam ST_EVAL      = 3'd6;
    localparam ST_DONE      = 3'd7;

    reg [2:0] state;

    // Projection counters: row[0:IMG_H-1] col[0:IMG_W-1]
    (* ramstyle = "M9K" *) reg [9:0] row_cnt [0:IMG_H-1];
    (* ramstyle = "M9K" *) reg [9:0] col_cnt [0:IMG_W-1];

    // Scan indices
    reg [COORD_W-1:0] scan_idx;
    reg [9:0] scan_val;

    // Row scan results
    reg [COORD_W-1:0] row_span_start, row_span_end;
    reg [9:0] row_span_acc;
    reg [COORD_W-1:0] best_row_start, best_row_end;
    reg [9:0] best_row_acc;
    reg row_in_span;

    // Col scan results
    reg [COORD_W-1:0] col_span_start, col_span_end;
    reg [9:0] col_span_acc;
    reg [COORD_W-1:0] best_col_start, best_col_end;
    reg [9:0] best_col_acc;
    reg col_in_span;

    // Separate clear indices: row_clear goes 0..IMG_H-1, col_clear goes 0..IMG_W-1
    reg [COORD_W-1:0] clear_idx;

    // pix_x/pix_y boundary protection
    wire pix_x_ok = (pix_x < IMG_W);
    wire pix_y_ok = (pix_y < IMG_H);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            plate_valid <= 1'b0;
            plate_x0 <= 0; plate_y0 <= 0;
            plate_x1 <= 0; plate_y1 <= 0;
            plate_score <= 0;

            scan_idx <= 0;
            row_span_start <= 0; row_span_end <= 0; row_span_acc <= 0;
            best_row_start <= 0; best_row_end <= 0; best_row_acc <= 0;
            row_in_span <= 1'b0;
            col_span_start <= 0; col_span_end <= 0; col_span_acc <= 0;
            best_col_start <= 0; best_col_end <= 0; best_col_acc <= 0;
            col_in_span <= 1'b0;
            clear_idx <= 0;

        end else begin
            case (state)
                ST_IDLE: begin
                    if (frame_start) begin
                        clear_idx <= 0;
                        state <= ST_CLEAR_ROW;
                    end
                end

                ST_CLEAR_ROW: begin
                    if (clear_idx < IMG_H)
                        row_cnt[clear_idx] <= 10'd0;
                    if (clear_idx == IMG_H - 1) begin
                        clear_idx <= 0;
                        state <= ST_CLEAR_COL;
                    end else begin
                        clear_idx <= clear_idx + 1;
                    end
                end

                ST_CLEAR_COL: begin
                    if (clear_idx < IMG_W)
                        col_cnt[clear_idx] <= 10'd0;
                    if (clear_idx == IMG_W - 1) begin
                        clear_idx <= 0;
                        state <= ST_ACCUM;
                    end else begin
                        clear_idx <= clear_idx + 1;
                    end
                end

                ST_ACCUM: begin
                    if (pix_valid && candidate && pix_x_ok && pix_y_ok) begin
                        row_cnt[pix_y] <= row_cnt[pix_y] + 10'd1;
                        col_cnt[pix_x] <= col_cnt[pix_x] + 10'd1;
                    end
                    if (frame_end) begin
                        scan_idx <= 0;
                        state <= ST_SCAN_ROWS;
                        row_span_start <= 0; row_span_end <= 0; row_span_acc <= 0;
                        best_row_start <= 0; best_row_end <= 0; best_row_acc <= 0;
                        row_in_span <= 1'b0;
                    end
                end

                ST_SCAN_ROWS: begin
                    if (scan_idx < IMG_H) begin
                        scan_val <= row_cnt[scan_idx];
                        if (row_cnt[scan_idx] >= ROW_THRESHOLD) begin
                            if (!row_in_span) begin
                                row_span_start <= scan_idx;
                                row_span_acc <= row_cnt[scan_idx];
                                row_in_span <= 1'b1;
                            end else begin
                                row_span_acc <= row_span_acc + row_cnt[scan_idx];
                                row_span_end <= scan_idx;
                            end
                        end else if (row_in_span) begin
                            if (row_span_end - row_span_start > best_row_end - best_row_start) begin
                                best_row_start <= row_span_start;
                                best_row_end <= row_span_end;
                                best_row_acc <= row_span_acc;
                            end
                            row_in_span <= 1'b0;
                        end
                    end

                    if (scan_idx == IMG_H - 1) begin
                        if (row_in_span) begin
                            row_span_end <= scan_idx;
                            if (scan_idx - row_span_start > best_row_end - best_row_start) begin
                                best_row_start <= row_span_start;
                                best_row_end <= scan_idx;
                                best_row_acc <= row_span_acc;
                            end
                        end
                        scan_idx <= 0;
                        state <= ST_SCAN_COLS;
                        col_span_start <= 0; col_span_end <= 0; col_span_acc <= 0;
                        best_col_start <= 0; best_col_end <= 0; best_col_acc <= 0;
                        col_in_span <= 1'b0;
                    end else begin
                        scan_idx <= scan_idx + 1;
                    end
                end

                ST_SCAN_COLS: begin
                    if (scan_idx < IMG_W) begin
                        scan_val <= col_cnt[scan_idx];
                        if (col_cnt[scan_idx] >= COL_THRESHOLD) begin
                            if (!col_in_span) begin
                                col_span_start <= scan_idx;
                                col_span_acc <= col_cnt[scan_idx];
                                col_in_span <= 1'b1;
                            end else begin
                                col_span_acc <= col_span_acc + col_cnt[scan_idx];
                                col_span_end <= scan_idx;
                            end
                        end else if (col_in_span) begin
                            if (col_span_end - col_span_start > best_col_end - best_col_start) begin
                                best_col_start <= col_span_start;
                                best_col_end <= col_span_end;
                                best_col_acc <= col_span_acc;
                            end
                            col_in_span <= 1'b0;
                        end
                    end

                    if (scan_idx == IMG_W - 1) begin
                        if (col_in_span) begin
                            col_span_end <= scan_idx;
                            if (scan_idx - col_span_start > best_col_end - best_col_start) begin
                                best_col_start <= col_span_start;
                                best_col_end <= scan_idx;
                                best_col_acc <= col_span_acc;
                            end
                        end
                        state <= ST_EVAL;
                    end else begin
                        scan_idx <= scan_idx + 1;
                    end
                end

                ST_EVAL: begin
                    plate_y0 <= best_row_start;
                    plate_y1 <= best_row_end;
                    plate_x0 <= best_col_start;
                    plate_x1 <= best_col_end;
                    plate_score <= best_row_acc + best_col_acc;

                    if ((best_col_end >= best_col_start) &&
                        (best_row_end >= best_row_start) &&
                        (best_col_end - best_col_start + 1 >= 120) &&
                        (best_row_end - best_row_start + 1 >= 30)) begin
                        plate_valid <= 1'b1;
                    end else begin
                        plate_valid <= 1'b0;
                    end
                    state <= ST_DONE;
                end

                ST_DONE: begin
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
