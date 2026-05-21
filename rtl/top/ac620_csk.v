`include "../common/video_defs.vh"

module ac620_csk (
    input  wire         clk,
    input  wire         reset_n,

    // CMOS / OV5640 DVP
    output wire         cmos_sclk,
    inout  wire         cmos_sdat,
    input  wire         cmos_vsync,
    input  wire         cmos_href,
    input  wire         cmos_pclk,
    output wire         cmos_xclk,
    input  wire [7:0]   cmos_data,
    output wire         cmos_rst_n,
    output wire         cmos_pwdn,

    // SDRAM
    output wire         sdram_clk,
    output wire         sdram_cke,
    output wire         sdram_cs_n,
    output wire         sdram_we_n,
    output wire         sdram_cas_n,
    output wire         sdram_ras_n,
    output wire [1:0]   sdram_dqm,
    output wire [1:0]   sdram_ba,
    output wire [12:0]  sdram_addr,
    inout  wire [15:0]  sdram_dq,

    // VGA
    output wire         VGA_DCLK,
    output wire         VGA_HS,
    output wire         VGA_VS,
    output wire         VGA_BLANK,
    output wire [7:0]   VGA_RED,
    output wire [7:0]   VGA_GREEN,
    output wire [7:0]   VGA_BLUE
);
    wire [2:0] debug_mode;

    debug_mode_ctrl u_debug_mode_ctrl (
        .clk(clk),
        .rst_n(reset_n),
        .key_next_n(1'b1),  // No key assigned until board testing
        .debug_mode(debug_mode)
    );

    // VGA source signals from baseline
    wire [7:0] vga_src_r;
    wire [7:0] vga_src_g;
    wire [7:0] vga_src_b;

    // ISP/LPR signals — not yet connected (Task 7+)
    wire [7:0]  gray_dbg = 8'd0;
    wire        edge_dbg = 1'b0;
    wire        binary_dbg = 1'b0;
    wire        candidate_dbg = 1'b0;
    wire [7:0]  overlay_r_dbg = vga_src_r;
    wire [7:0]  overlay_g_dbg = vga_src_g;
    wire [7:0]  overlay_b_dbg = vga_src_b;

    OV5640_SDRAM u_baseline (
        .clk        (clk),
        .reset_n    (reset_n),

        .cmos_sclk  (cmos_sclk),
        .cmos_sdat  (cmos_sdat),
        .cmos_vsync (cmos_vsync),
        .cmos_href  (cmos_href),
        .cmos_pclk  (cmos_pclk),
        .cmos_xclk  (cmos_xclk),
        .cmos_data  (cmos_data),
        .cmos_rst_n (cmos_rst_n),
        .cmos_pwdn  (cmos_pwdn),

        .sdram_clk  (sdram_clk),
        .sdram_cke  (sdram_cke),
        .sdram_cs_n (sdram_cs_n),
        .sdram_we_n (sdram_we_n),
        .sdram_cas_n(sdram_cas_n),
        .sdram_ras_n(sdram_ras_n),
        .sdram_dqm  (sdram_dqm),
        .sdram_ba   (sdram_ba),
        .sdram_addr (sdram_addr),
        .sdram_dq   (sdram_dq),

        // VGA timing: pass through
        .VGA_DCLK   (VGA_DCLK),
        .VGA_HS     (VGA_HS),
        .VGA_VS     (VGA_VS),
        .VGA_BLANK  (VGA_BLANK),

        // VGA RGB: route through debug mux
        .VGA_RED    (vga_src_r),
        .VGA_GREEN  (vga_src_g),
        .VGA_BLUE   (vga_src_b)
    );

    debug_video_mux u_mux (
        .debug_mode (debug_mode),

        .vga_r_in   (vga_src_r),
        .vga_g_in   (vga_src_g),
        .vga_b_in   (vga_src_b),

        .gray       (gray_dbg),
        .edge_det   (edge_dbg),
        .binary     (binary_dbg),
        .candidate  (candidate_dbg),

        .overlay_r  (overlay_r_dbg),
        .overlay_g  (overlay_g_dbg),
        .overlay_b  (overlay_b_dbg),

        .vga_r_out  (VGA_RED),
        .vga_g_out  (VGA_GREEN),
        .vga_b_out  (VGA_BLUE)
    );
endmodule
