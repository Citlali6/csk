module char_normalizer (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire binary,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    input  wire [10:0] char_x0,
    input  wire [10:0] char_x1,
    input  wire [10:0] char_y0,
    input  wire [10:0] char_y1,
    input  wire frame_end,
    output reg  norm_valid,
    output reg  [511:0] norm_bits
);
    // Map variable-size character box to 16x32 grid using nearest-neighbor
    // For each of the 512 positions (16 cols * 32 rows), map back to source coord

    parameter T_W = 16;
    parameter T_H = 32;

    reg [7:0] col_phase;  // 0..15 column accumulator
    reg [7:0] row_phase;  // 0..31 row accumulator
    reg [8:0]  bit_cnt;    // 0..511 bit index

    wire [10:0] src_w = char_x1 - char_x0 + 1;
    wire [10:0] src_h = char_y1 - char_y0 + 1;

    // Fixed-point accumulators: phase += step
    // step = (src_dim << 8) / T_dim, using approximation
    // For simplicity, use src_w/16 and src_h/32 directly
    // col = char_x0 + (col_phase * src_w) / (T_W << 8) simplified:
    // col = char_x0 + (col_phase >> 4) * src_w / T_W

    // Actually use a simpler approach: one clock per template pixel
    // Phase accumulator approach: step = (src_dim * 256) / T_dim
    // col_phase accumulates step_c; pixel sampled at integer phase overflow

    wire [10:0] step_c = (src_w << 4) / T_W;  // src_w / 16 * 16 (fixed-point 8.4)
    wire [10:0] step_r = (src_h << 5) / T_H;  // src_h / 32 * 32 (fixed-point 10.5)

    reg [1:0] state;
    localparam ST_IDLE    = 2'd0;
    localparam ST_ACCUM   = 2'd1;
    localparam ST_DONE    = 2'd2;

    reg [10:0] cur_col, cur_row;
    reg [10:0] row_acc;  // 10.5 fixed-point row position

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            norm_valid <= 1'b0;
            norm_bits <= 512'd0;
            bit_cnt <= 0;
            cur_col <= 0; cur_row <= 0;
            row_acc <= 0; col_phase <= 0;
        end else begin
            case (state)
                ST_IDLE: begin
                    norm_valid <= 1'b0;
                    if (frame_end) begin
                        state <= ST_ACCUM;
                        cur_col <= char_x0;
                        cur_row <= char_y0;
                        row_acc <= 0;
                        bit_cnt <= 0;
                        norm_bits <= 512'd0;
                    end
                end

                ST_ACCUM: begin
                    // Process one template pixel per cycle
                    // col = (T_col_idx % T_W)
                    // row = (T_row_idx / T_W) where T_row_idx = bit_cnt
                    // Map to source: src_x = char_x0 + (T_col * src_w) / T_W
                    //              src_y = char_y0 + (T_row * src_h) / T_H

                    // Simple: iterate 32 rows, 16 cols each
                    // cur_col tracks current source column within char box
                    // cur_row tracks current source row

                    if (bit_cnt < 9'd512) begin
                        // Source coordinate for current template pixel
                        // Template col = bit_cnt[3:0], row = bit_cnt[8:4]
                        // src_x = char_x0 + (col_idx * src_w) >> 4
                        // src_y = char_y0 + (row_idx * src_h) >> 5
                        norm_bits[bit_cnt] <= binary &&
                            (pix_x >= char_x0 + ((bit_cnt[3:0] * src_w) >> 4)) &&
                            (pix_x <  char_x0 + (((bit_cnt[3:0] + 1) * src_w) >> 4)) &&
                            (pix_y >= char_y0 + ((bit_cnt[8:4] * src_h) >> 5)) &&
                            (pix_y <  char_y0 + (((bit_cnt[8:4] + 1) * src_h) >> 5));

                        bit_cnt <= bit_cnt + 1;
                        if (bit_cnt == 9'd511)
                            state <= ST_DONE;
                    end
                end

                ST_DONE: begin
                    norm_valid <= 1'b1;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
