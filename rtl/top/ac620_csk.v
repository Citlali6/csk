`include "../common/video_defs.vh"

module ac620_csk (
    input  wire         clk, input wire reset_n, input wire key_next_n,
    output wire         cmos_sclk,
    inout  wire         cmos_sdat,
    input  wire         cmos_vsync, cmos_href, cmos_pclk,
    output wire         cmos_xclk,
    input  wire [7:0]   cmos_data,
    output wire         cmos_rst_n, cmos_pwdn,
    output wire         sdram_clk, sdram_cke, sdram_cs_n, sdram_we_n, sdram_cas_n, sdram_ras_n,
    output wire [1:0]   sdram_dqm, sdram_ba,
    output wire [12:0]  sdram_addr, inout wire [15:0] sdram_dq,
    output wire         VGA_DCLK, VGA_HS, VGA_VS, VGA_BLANK,
    output wire [7:0]   VGA_RED, VGA_GREEN, VGA_BLUE
);
    wire [2:0] dbg;
    debug_mode_ctrl u0 (.clk(clk),.rst_n(reset_n),.key_next_n(key_next_n),.debug_mode(dbg));
    wire [7:0] sr,sg,sb; wire [10:0] vx,vy;
    wire dvs,dhr,dck; wire [15:0] ddt;
    OV5640_SDRAM u1 (.clk(clk),.reset_n(reset_n),
        .cmos_sclk(cmos_sclk),.cmos_sdat(cmos_sdat),.cmos_vsync(cmos_vsync),
        .cmos_href(cmos_href),.cmos_pclk(cmos_pclk),.cmos_xclk(cmos_xclk),
        .cmos_data(cmos_data),.cmos_rst_n(cmos_rst_n),.cmos_pwdn(cmos_pwdn),
        .sdram_clk(sdram_clk),.sdram_cke(sdram_cke),.sdram_cs_n(sdram_cs_n),
        .sdram_we_n(sdram_we_n),.sdram_cas_n(sdram_cas_n),.sdram_ras_n(sdram_ras_n),
        .sdram_dqm(sdram_dqm),.sdram_ba(sdram_ba),.sdram_addr(sdram_addr),.sdram_dq(sdram_dq),
        .VGA_DCLK(VGA_DCLK),.VGA_HS(VGA_HS),.VGA_VS(VGA_VS),.VGA_BLANK(VGA_BLANK),
        .VGA_RED(sr),.VGA_GREEN(sg),.VGA_BLUE(sb),.VGA_X(vx),.VGA_Y(vy),
        .DVP_VSYNC(dvs),.DVP_HREF(dhr),.DVP_CLKEN(dck),.DVP_DATA(ddt));

    // ISP chain
    wire pv,fs,fe,ls,le; wire [10:0] px,py;
    pixel_counter u_pc (.clk(cmos_pclk),.rst_n(reset_n),.pix_clken(dck),.frame_vsync(dvs),.line_href(dhr),
        .pix_valid(pv),.pix_x(px),.pix_y(py),.frame_start(fs),.frame_end(fe),.line_start(ls),.line_end(le));
    wire [7:0] gy;
    rgb565_to_gray u_gy (.rgb565(ddt),.gray(gy));
    wire wv,ed; wire [7:0] a,b,c,d,e,f,g,h,i;
    wire [10:0] wx,wy,es;
    line_buffer_3x3 u_lb (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.pix_gray(gy),.pix_x(px),.pix_y(py),
        .win_valid(wv),.p00(a),.p01(b),.p02(c),.p10(d),.p11(e),.p12(f),.p20(g),.p21(h),.p22(i),.win_x(wx),.win_y(wy));
    sobel_edge u_se (.p00(a),.p01(b),.p02(c),.p10(d),.p11(e),.p12(f),.p20(g),.p21(h),.p22(i),
        .threshold(8'd40),.edge_det(ed),.strength(es));

    // LPR chain (up to char_segmenter)
    wire is,bm,ca; wire [10:0] sx0=80,sy0=120,sx1=720,sy1=480;
    plate_pixel_classifier u_pc2 (.rgb565(ddt),.edge_det(ed),.pix_x(px),.pix_y(py),
        .search_x0(sx0),.search_y0(sy0),.search_x1(sx1),.search_y1(sy1),.in_search(is),.blue_mask(bm),.candidate(ca));
    wire pv2; wire [10:0] px0,py0,px1,py1; wire [15:0] ps;
    projection_locator u_pl (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.candidate(ca),.pix_x(px),.pix_y(py),
        .frame_start(fs),.frame_end(fe),.plate_valid(pv2),.plate_x0(px0),.plate_y0(py0),.plate_x1(px1),.plate_y1(py1),.plate_score(ps));
    wire rv; wire [10:0] rx0,ry0,rx1,ry1;
    roi_tracker u_rt (.clk(clk),.rst_n(reset_n),.plate_valid(pv2),.plate_x0(px0),.plate_y0(py0),.plate_x1(px1),.plate_y1(py1),
        .stable_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1));
    wire ir,bn;
    roi_binarizer u_rb (.pix_valid(pv),.pix_gray(gy),.pix_x(px),.pix_y(py),.roi_valid(rv),.roi_x0(rx0),.roi_y0(ry0),
        .roi_x1(rx1),.roi_y1(ry1),.fixed_threshold(8'd100),.threshold_mode(2'd0),.roi_mean_threshold(8'd0),.in_roi(ir),.binary(bn));
    wire cv; wire [10:0] c0a,c0b,c1a,c1b,c2a,c2b,c3a,c3b,c4a,c4b,c5a,c5b,c6a,c6b,cya,cyb;
    char_segmenter u_cs (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.binary(bn),.in_roi(ir),.pix_x(px),.pix_y(py),
        .frame_end(fe),.roi_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1),
        .chars_valid(cv),.char0_x0(c0a),.char0_x1(c0b),.char1_x0(c1a),.char1_x1(c1b),
        .char2_x0(c2a),.char2_x1(c2b),.char3_x0(c3a),.char3_x1(c3b),.char4_x0(c4a),.char4_x1(c4b),
        .char5_x0(c5a),.char5_x1(c5b),.char6_x0(c6a),.char6_x1(c6b),.char_y0(cya),.char_y1(cyb));

    // CDC + overlay + mux
    wire [7:0] ovr,ovg,ovb;
    overlay_renderer u_ov (.clk(VGA_DCLK),.rst_n(reset_n),.vga_r_in(sr),.vga_g_in(sg),.vga_b_in(sb),
        .pix_x(vx),.pix_y(vy),.pix_valid(1'b1),
        .roi_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1),
        .chars_valid(cv),.char0_x0(c0a),.char0_x1(c0b),.char1_x0(c1a),.char1_x1(c1b),
        .char2_x0(c2a),.char2_x1(c2b),.char3_x0(c3a),.char3_x1(c3b),.char4_x0(c4a),.char4_x1(c4b),
        .char5_x0(c5a),.char5_x1(c5b),.char6_x0(c6a),.char6_x1(c6b),.char_y0(cya),.char_y1(cyb),
        .stable_ascii6(48'h594131323334),.stable_valid(1'b0),
        .vga_r_out(ovr),.vga_g_out(ovg),.vga_b_out(ovb));
    debug_video_mux u_dm (.debug_mode(dbg),.vga_r_in(sr),.vga_g_in(sg),.vga_b_in(sb),
        .gray({sr[7:3],sr[7:2]}),.edge_det(1'b0),.binary(1'b0),.candidate(1'b0),
        .overlay_r(ovr),.overlay_g(ovg),.overlay_b(ovb),
        .vga_r_out(VGA_RED),.vga_g_out(VGA_GREEN),.vga_b_out(VGA_BLUE));
endmodule
