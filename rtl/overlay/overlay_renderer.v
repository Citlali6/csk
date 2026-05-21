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

    // Font ROM access
    output reg  [7:0]  ascii_addr,
    input  wire [7:0]  ascii_row,

    output reg  [7:0]  vga_r_out,
    output reg  [7:0]  vga_g_out,
    output reg  [7:0]  vga_b_out
);
    // Colors
    localparam RED    = {8'hff, 8'h00, 8'h00};
    localparam GREEN  = {8'h00, 8'hff, 8'h00};
    localparam YELLOW = {8'hff, 8'hff, 8'h00};
    localparam WHITE  = {8'hff, 8'hff, 8'hff};

    // Check if current pixel is on a box border (2-pixel wide)
    wire on_roi_edge = roi_valid && (
        ((pix_x >= roi_x0) && (pix_x <= roi_x0 + 1) && (pix_y >= roi_y0) && (pix_y <= roi_y1)) ||
        ((pix_x >= roi_x1 - 1) && (pix_x <= roi_x1) && (pix_y >= roi_y0) && (pix_y <= roi_y1)) ||
        ((pix_y >= roi_y0) && (pix_y <= roi_y0 + 1) && (pix_x >= roi_x0) && (pix_x <= roi_x1)) ||
        ((pix_y >= roi_y1 - 1) && (pix_y <= roi_y1) && (pix_x >= roi_x0) && (pix_x <= roi_x1))
    );

    wire on_char_edge;
    reg [6:0] char_edge;

    integer ci;
    always @(*) begin
        char_edge = 7'd0;
        for (ci = 0; ci < 7; ci = ci + 1) begin
            case (ci)
                0: char_edge[0] = chars_valid && (
                    ((pix_x >= char0_x0) && (pix_x <= char0_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char0_x1 - 1) && (pix_x <= char0_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char0_x0) && (pix_x <= char0_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char0_x0) && (pix_x <= char0_x1)));
                1: char_edge[1] = chars_valid && (
                    ((pix_x >= char1_x0) && (pix_x <= char1_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char1_x1 - 1) && (pix_x <= char1_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char1_x0) && (pix_x <= char1_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char1_x0) && (pix_x <= char1_x1)));
                2: char_edge[2] = chars_valid && (
                    ((pix_x >= char2_x0) && (pix_x <= char2_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char2_x1 - 1) && (pix_x <= char2_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char2_x0) && (pix_x <= char2_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char2_x0) && (pix_x <= char2_x1)));
                3: char_edge[3] = chars_valid && (
                    ((pix_x >= char3_x0) && (pix_x <= char3_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char3_x1 - 1) && (pix_x <= char3_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char3_x0) && (pix_x <= char3_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char3_x0) && (pix_x <= char3_x1)));
                4: char_edge[4] = chars_valid && (
                    ((pix_x >= char4_x0) && (pix_x <= char4_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char4_x1 - 1) && (pix_x <= char4_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char4_x0) && (pix_x <= char4_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char4_x0) && (pix_x <= char4_x1)));
                5: char_edge[5] = chars_valid && (
                    ((pix_x >= char5_x0) && (pix_x <= char5_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char5_x1 - 1) && (pix_x <= char5_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char5_x0) && (pix_x <= char5_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char5_x0) && (pix_x <= char5_x1)));
                6: char_edge[6] = chars_valid && (
                    ((pix_x >= char6_x0) && (pix_x <= char6_x0 + 1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_x >= char6_x1 - 1) && (pix_x <= char6_x1) && (pix_y >= char_y0) && (pix_y <= char_y1)) ||
                    ((pix_y >= char_y0) && (pix_y <= char_y0 + 1) && (pix_x >= char6_x0) && (pix_x <= char6_x1)) ||
                    ((pix_y >= char_y1 - 1) && (pix_y <= char_y1) && (pix_x >= char6_x0) && (pix_x <= char6_x1)));
            endcase
        end
    end

    assign on_char_edge = |char_edge;

    // Text rendering: display result string at top-left area (column 10, row 10)
    // Each char is 8 columns wide, so result occupies 8*7=56 pixels
    wire [10:0] text_base_x = 11'd10;
    wire [10:0] text_base_y = 11'd10;
    wire [2:0]  char_idx = (pix_x >= text_base_x) ? ((pix_x - text_base_x) >> 3) : 3'd0;
    wire [2:0]  font_col = pix_x[2:0];
    wire [3:0]  font_row = (pix_y >= text_base_y && pix_y < text_base_y + 11'd16) ?
                           pix_y[3:0] - text_base_y[3:0] : 4'd0;
    wire        in_text_area = (pix_y >= text_base_y) && (pix_y < text_base_y + 11'd16) &&
                               (pix_x >= text_base_x) && (pix_x < text_base_x + 11'd56);

    // Select which ASCII char to display
    reg [7:0] disp_char;
    always @(*) begin
        case (char_idx)
            3'd0: disp_char = 8'hd3;  // placeholder for 渝
            3'd1: disp_char = stable_ascii6[47:40];
            3'd2: disp_char = stable_ascii6[39:32];
            3'd3: disp_char = stable_ascii6[31:24];
            3'd4: disp_char = stable_ascii6[23:16];
            3'd5: disp_char = stable_ascii6[15:8];
            3'd6: disp_char = stable_ascii6[7:0];
        endcase
    end

    // Font ROM lookup (ASCII only for now)
    wire [7:0] font_bits;
    font_rom_ascii u_font_ascii (
        .ascii(disp_char),
        .row(font_row[3:0]),
        .bits(font_bits)
    );
    wire font_pixel_on = in_text_area && font_bits[7 - font_col];

    // Output mux
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vga_r_out <= 8'd0;
            vga_g_out <= 8'd0;
            vga_b_out <= 8'd0;
            ascii_addr <= 8'd0;
        end else begin
            if (on_roi_edge) begin
                vga_r_out <= RED[23:16];
                vga_g_out <= RED[15:8];
                vga_b_out <= RED[7:0];
            end else if (on_char_edge) begin
                vga_r_out <= GREEN[23:16];
                vga_g_out <= GREEN[15:8];
                vga_b_out <= GREEN[7:0];
            end else if (font_pixel_on) begin
                vga_r_out <= WHITE[23:16];
                vga_g_out <= WHITE[15:8];
                vga_b_out <= WHITE[7:0];
            end else begin
                vga_r_out <= vga_r_in;
                vga_g_out <= vga_g_in;
                vga_b_out <= vga_b_in;
            end
        end
    end
endmodule
