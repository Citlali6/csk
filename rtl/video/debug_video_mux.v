`include "../common/video_defs.vh"

module debug_video_mux (
    input  wire [2:0]  debug_mode,

    // VGA source (8-bit per channel from OV5640_SDRAM)
    input  wire [7:0]  vga_r_in,
    input  wire [7:0]  vga_g_in,
    input  wire [7:0]  vga_b_in,

    // ISP pipeline signals (connected in later tasks)
    input  wire [7:0]  gray,
    input  wire        edge_det,
    input  wire        binary,
    input  wire        candidate,

    // Overlay (from overlay_renderer, connected in Task 10)
    input  wire [7:0]  overlay_r,
    input  wire [7:0]  overlay_g,
    input  wire [7:0]  overlay_b,

    // Output to VGA pins
    output reg  [7:0]  vga_r_out,
    output reg  [7:0]  vga_g_out,
    output reg  [7:0]  vga_b_out
);
    // Grayscale computed from input RGB (approximation for 8-bit channels)
    wire [9:0] y_sum;
    wire [7:0] gray_from_rgb;

    assign y_sum = {2'b0, (vga_r_in >> 2)} + {2'b0, (vga_g_in >> 1)} + {2'b0, (vga_b_in >> 3)};
    assign gray_from_rgb = y_sum[7:0];

    always @(*) begin
        case (debug_mode)
            `DEBUG_GRAY: begin
                vga_r_out = gray_from_rgb;
                vga_g_out = gray_from_rgb;
                vga_b_out = gray_from_rgb;
            end
            `DEBUG_EDGE: begin
                vga_r_out = edge_det ? 8'hff : 8'h00;
                vga_g_out = edge_det ? 8'hff : 8'h00;
                vga_b_out = edge_det ? 8'hff : 8'h00;
            end
            `DEBUG_BINARY: begin
                vga_r_out = binary ? 8'hff : 8'h00;
                vga_g_out = binary ? 8'hff : 8'h00;
                vga_b_out = binary ? 8'hff : 8'h00;
            end
            `DEBUG_CANDIDATE: begin
                vga_r_out = candidate ? 8'h00 : 8'h00;
                vga_g_out = candidate ? 8'h00 : 8'h00;
                vga_b_out = candidate ? 8'hff : 8'h00;
            end
            `DEBUG_OVERLAY: begin
                vga_r_out = overlay_r;
                vga_g_out = overlay_g;
                vga_b_out = overlay_b;
            end
            default: begin
                vga_r_out = vga_r_in;
                vga_g_out = vga_g_in;
                vga_b_out = vga_b_in;
            end
        endcase
    end
endmodule
