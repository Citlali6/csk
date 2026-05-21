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
        .key_next_n(1'b1),  // No key assigned until debug display task
        .debug_mode(debug_mode)
    );

    // Instantiate vendor baseline top with all ports passed through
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

        .VGA_DCLK   (VGA_DCLK),
        .VGA_HS     (VGA_HS),
        .VGA_VS     (VGA_VS),
        .VGA_BLANK  (VGA_BLANK),
        .VGA_RED    (VGA_RED),
        .VGA_GREEN  (VGA_GREEN),
        .VGA_BLUE   (VGA_BLUE)
    );
endmodule
