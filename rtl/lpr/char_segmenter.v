module char_segmenter #(
    parameter COORD_W = 11
) (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire binary,
    input  wire in_roi,
    input  wire [COORD_W-1:0] pix_x,
    input  wire [COORD_W-1:0] pix_y,
    input  wire frame_end,
    input  wire roi_valid,
    input  wire [COORD_W-1:0] roi_x0,
    input  wire [COORD_W-1:0] roi_y0,
    input  wire [COORD_W-1:0] roi_x1,
    input  wire [COORD_W-1:0] roi_y1,
    output reg  chars_valid,
    output reg  [COORD_W-1:0] char0_x0,
    output reg  [COORD_W-1:0] char0_x1,
    output reg  [COORD_W-1:0] char1_x0,
    output reg  [COORD_W-1:0] char1_x1,
    output reg  [COORD_W-1:0] char2_x0,
    output reg  [COORD_W-1:0] char2_x1,
    output reg  [COORD_W-1:0] char3_x0,
    output reg  [COORD_W-1:0] char3_x1,
    output reg  [COORD_W-1:0] char4_x0,
    output reg  [COORD_W-1:0] char4_x1,
    output reg  [COORD_W-1:0] char5_x0,
    output reg  [COORD_W-1:0] char5_x1,
    output reg  [COORD_W-1:0] char6_x0,
    output reg  [COORD_W-1:0] char6_x1,
    output reg  [COORD_W-1:0] char_y0,
    output reg  [COORD_W-1:0] char_y1
);
    wire [COORD_W+3:0] plate_w = roi_x1 - roi_x0 + 1;
    wire [COORD_W-1:0] left_margin = plate_w[COORD_W+3:4];
    wire [COORD_W-1:0] gap;
    wire [COORD_W-1:0] char_w;

    assign gap = {1'b0, plate_w[COORD_W+2:5]};
    assign char_w = (plate_w - (left_margin << 1) - (gap * 11'd6)) / 11'd7;

    wire [COORD_W-1:0] mid_gap = gap * 11'd2;
    reg  [COORD_W-1:0] c0, c1, c2, c3, c4, c5, c6;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            chars_valid <= 1'b0;
            char_y0 <= 0; char_y1 <= 0;
            char0_x0 <= 0; char0_x1 <= 0;
            char1_x0 <= 0; char1_x1 <= 0;
            char2_x0 <= 0; char2_x1 <= 0;
            char3_x0 <= 0; char3_x1 <= 0;
            char4_x0 <= 0; char4_x1 <= 0;
            char5_x0 <= 0; char5_x1 <= 0;
            char6_x0 <= 0; char6_x1 <= 0;
        end else if (frame_end && roi_valid) begin
            char_y0 <= roi_y0;
            char_y1 <= roi_y1;

            c0 = roi_x0 + left_margin;
            c1 = c0 + char_w + gap;
            c2 = c1 + char_w + gap + mid_gap;
            c3 = c2 + char_w + gap;
            c4 = c3 + char_w + gap;
            c5 = c4 + char_w + gap;
            c6 = c5 + char_w + gap;

            char0_x0 <= c0;      char0_x1 <= c0 + char_w - 1;
            char1_x0 <= c1;      char1_x1 <= c1 + char_w - 1;
            char2_x0 <= c2;      char2_x1 <= c2 + char_w - 1;
            char3_x0 <= c3;      char3_x1 <= c3 + char_w - 1;
            char4_x0 <= c4;      char4_x1 <= c4 + char_w - 1;
            char5_x0 <= c5;      char5_x1 <= c5 + char_w - 1;
            char6_x0 <= c6;      char6_x1 <= c6 + char_w - 1;

            chars_valid <= 1'b1;
        end
    end
endmodule
