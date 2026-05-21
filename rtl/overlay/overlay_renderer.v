module overlay_renderer (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  vga_r_in,
    input  wire [7:0]  vga_g_in,
    input  wire [7:0]  vga_b_in,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    input  wire        pix_valid,

    // ROI from LPR pipeline
    input  wire        roi_valid,
    input  wire [10:0] roi_x0,
    input  wire [10:0] roi_y0,
    input  wire [10:0] roi_x1,
    input  wire [10:0] roi_y1,

    // Char boxes
    input  wire        chars_valid,
    input  wire [10:0] char0_x0, input wire [10:0] char0_x1,
    input  wire [10:0] char1_x0, input wire [10:0] char1_x1,
    input  wire [10:0] char2_x0, input wire [10:0] char2_x1,
    input  wire [10:0] char3_x0, input wire [10:0] char3_x1,
    input  wire [10:0] char4_x0, input wire [10:0] char4_x1,
    input  wire [10:0] char5_x0, input wire [10:0] char5_x1,
    input  wire [10:0] char6_x0, input wire [10:0] char6_x1,
    input  wire [10:0] char_y0,
    input  wire [10:0] char_y1,

    // Recognition result
    input  wire [47:0] stable_ascii6,
    input  wire        stable_valid,

    output reg  [7:0]  vga_r_out,
    output reg  [7:0]  vga_g_out,
    output reg  [7:0]  vga_b_out
);
    localparam RED    = 24'hFF0000;
    localparam GREEN  = 24'h00FF00;
    localparam YELLOW = 24'hFFFF00;
    localparam WHITE  = 24'hFFFFFF;

    // ROI edge detection (2-pixel thick)
    wire on_roi_edge = roi_valid && (
        ((pix_x >= roi_x0) && (pix_x <= roi_x0 + 1) && (pix_y >= roi_y0) && (pix_y <= roi_y1)) ||
        ((pix_x >= roi_x1 - 1) && (pix_x <= roi_x1) && (pix_y >= roi_y0) && (pix_y <= roi_y1)) ||
        ((pix_y >= roi_y0) && (pix_y <= roi_y0 + 1) && (pix_x >= roi_x0) && (pix_x <= roi_x1)) ||
        ((pix_y >= roi_y1 - 1) && (pix_y <= roi_y1) && (pix_x >= roi_x0) && (pix_x <= roi_x1))
    );

    // Helper function: char box edge
    function is_char_edge;
        input [10:0] cx0, cx1, cy0, cy1;
        begin
            is_char_edge = ((pix_x >= cx0) && (pix_x <= cx0 + 1) && (pix_y >= cy0) && (pix_y <= cy1)) ||
                           ((pix_x >= cx1 - 1) && (pix_x <= cx1) && (pix_y >= cy0) && (pix_y <= cy1)) ||
                           ((pix_y >= cy0) && (pix_y <= cy0 + 1) && (pix_x >= cx0) && (pix_x <= cx1)) ||
                           ((pix_y >= cy1 - 1) && (pix_y <= cy1) && (pix_x >= cx0) && (pix_x <= cx1));
        end
    endfunction

    wire on_char_edge = chars_valid && (
        is_char_edge(char0_x0, char0_x1, char_y0, char_y1) ||
        is_char_edge(char1_x0, char1_x1, char_y0, char_y1) ||
        is_char_edge(char2_x0, char2_x1, char_y0, char_y1) ||
        is_char_edge(char3_x0, char3_x1, char_y0, char_y1) ||
        is_char_edge(char4_x0, char4_x1, char_y0, char_y1) ||
        is_char_edge(char5_x0, char5_x1, char_y0, char_y1) ||
        is_char_edge(char6_x0, char6_x1, char_y0, char_y1)
    );

    // Text rendering: 渝(16px) + 6 ASCII chars(8px each) = 64px total
    wire [10:0] text_y0    = 11'd10;
    wire [10:0] text_x0    = 11'd10;         // start of 渝
    wire [10:0] ascii_x0   = text_x0 + 11'd16; // ASCII starts after 16px 渝
    wire [10:0] text_x1    = ascii_x0 + 11'd48; // 6 chars * 8px

    // ASCII: char_idx 0..5 for 6 chars, starting at ascii_x0
    wire [2:0]  char_idx   = (pix_x >= ascii_x0 && pix_x < text_x1) ?
                             ((pix_x - ascii_x0) >> 3) : 3'd0;
    wire [2:0]  font_col   = (pix_x - ascii_x0) & 3'd7;
    wire [3:0]  font_row   = (pix_y >= text_y0 && pix_y < text_y0 + 11'd16) ?
                             (pix_y[3:0] - text_y0[3:0]) : 4'd0;
    wire        in_text_ascii = (pix_y >= text_y0) && (pix_y < text_y0 + 11'd16) &&
                                (pix_x >= ascii_x0) && (pix_x < text_x1);

    // Province "渝": 16x16 at (text_x0, text_y0)
    wire        in_text_yu   = (pix_y >= text_y0) && (pix_y < text_y0 + 11'd16) &&
                               (pix_x >= text_x0) && (pix_x < ascii_x0);
    wire [3:0]  yu_col = pix_x[3:0] - text_x0[3:0];
    wire [3:0]  yu_row = pix_y[3:0] - text_y0[3:0];

    // 6 ASCII chars after 渝: char_idx 0→stable_ascii6[47:40] .. 5→[7:0]
    reg [7:0] disp_char;
    always @(*) begin
        case (char_idx)
            3'd0: disp_char = stable_ascii6[47:40];
            3'd1: disp_char = stable_ascii6[39:32];
            3'd2: disp_char = stable_ascii6[31:24];
            3'd3: disp_char = stable_ascii6[23:16];
            3'd4: disp_char = stable_ascii6[15:8];
            3'd5: disp_char = stable_ascii6[7:0];
            default: disp_char = 8'h3f;
        endcase
    end

    // Font ROM lookup
    wire [7:0] ascii_bits;
    font_rom_ascii u_ascii (
        .ascii(disp_char),
        .row(font_row),
        .bits(ascii_bits)
    );
    wire ascii_pixel = in_text_ascii && ascii_bits[7 - font_col];

    // "渝" Chinese font
    wire [15:0] yu_bits;
    font_rom_cn_yu u_yu (
        .row(yu_row),
        .bits(yu_bits)
    );
    wire yu_pixel = in_text_yu && yu_bits[15 - yu_col];

    // Output mux
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vga_r_out <= 8'd0;
            vga_g_out <= 8'd0;
            vga_b_out <= 8'd0;
        end else begin
            if (on_roi_edge) begin
                {vga_r_out, vga_g_out, vga_b_out} <= RED;
            end else if (on_char_edge) begin
                {vga_r_out, vga_g_out, vga_b_out} <= GREEN;
            end else if (yu_pixel) begin
                {vga_r_out, vga_g_out, vga_b_out} <= WHITE;
            end else if (ascii_pixel) begin
                {vga_r_out, vga_g_out, vga_b_out} <= WHITE;
            end else if (!stable_valid && in_text_ascii) begin
                {vga_r_out, vga_g_out, vga_b_out} <= YELLOW;
            end else begin
                vga_r_out <= vga_r_in;
                vga_g_out <= vga_g_in;
                vga_b_out <= vga_b_in;
            end
        end
    end
endmodule
