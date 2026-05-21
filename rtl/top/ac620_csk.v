`include "../common/video_defs.vh"

module ac620_csk (
    input  wire         clk,
    input  wire         reset_n,
    input  wire         key_next_n,

    output wire         cmos_sclk,    inout wire cmos_sdat,
    input  wire         cmos_vsync,   cmos_href,   cmos_pclk,
    output wire         cmos_xclk,
    input  wire [7:0]   cmos_data,
    output wire         cmos_rst_n,   cmos_pwdn,

    output wire         sdram_clk,    sdram_cke,   sdram_cs_n,
    output wire         sdram_we_n,   sdram_cas_n, sdram_ras_n,
    output wire [1:0]   sdram_dqm,    sdram_ba,
    output wire [12:0]  sdram_addr,   inout wire [15:0] sdram_dq,

    output wire         VGA_DCLK, VGA_HS, VGA_VS, VGA_BLANK,
    output wire [7:0]   VGA_RED, VGA_GREEN, VGA_BLUE
);
    // ============================================================
    // System clock domain (clk = 50MHz)
    // ============================================================
    wire [2:0] debug_mode;
    debug_mode_ctrl u_dbg (.clk(clk),.rst_n(reset_n),.key_next_n(key_next_n),.debug_mode(debug_mode));

    // ============================================================
    // Baseline + DVP tap
    // ============================================================
    wire [7:0]  vga_sr, vga_sg, vga_sb;
    wire [10:0] vga_x, vga_y;
    wire        dvp_vs, dvp_hr, dvp_ck;
    wire [15:0] dvp_dt;

    OV5640_SDRAM u_base (.clk(clk),.reset_n(reset_n),
        .cmos_sclk(cmos_sclk),.cmos_sdat(cmos_sdat),.cmos_vsync(cmos_vsync),
        .cmos_href(cmos_href),.cmos_pclk(cmos_pclk),.cmos_xclk(cmos_xclk),
        .cmos_data(cmos_data),.cmos_rst_n(cmos_rst_n),.cmos_pwdn(cmos_pwdn),
        .sdram_clk(sdram_clk),.sdram_cke(sdram_cke),.sdram_cs_n(sdram_cs_n),
        .sdram_we_n(sdram_we_n),.sdram_cas_n(sdram_cas_n),.sdram_ras_n(sdram_ras_n),
        .sdram_dqm(sdram_dqm),.sdram_ba(sdram_ba),.sdram_addr(sdram_addr),.sdram_dq(sdram_dq),
        .VGA_DCLK(VGA_DCLK),.VGA_HS(VGA_HS),.VGA_VS(VGA_VS),.VGA_BLANK(VGA_BLANK),
        .VGA_RED(vga_sr),.VGA_GREEN(vga_sg),.VGA_BLUE(vga_sb),.VGA_X(vga_x),.VGA_Y(vga_y),
        .DVP_VSYNC(dvp_vs),.DVP_HREF(dvp_hr),.DVP_CLKEN(dvp_ck),.DVP_DATA(dvp_dt));

    // ============================================================
    // cmos_pclk domain — ISP + LPR + OCR (ALL in one clock domain)
    // ============================================================
    wire        pv, fs, fe, ls, le;
    wire [10:0] px, py;
    pixel_counter u_pc (.clk(cmos_pclk),.rst_n(reset_n),.pix_clken(dvp_ck),
        .frame_vsync(dvp_vs),.line_href(dvp_hr),
        .pix_valid(pv),.pix_x(px),.pix_y(py),.frame_start(fs),.frame_end(fe),
        .line_start(ls),.line_end(le));

    // ISP: grayscale
    wire [7:0] gy;
    rgb565_to_gray u_gy (.rgb565(dvp_dt),.gray(gy));

    // ISP: 3x3 + sobel
    wire wv, ed; wire [7:0] a,b,c,d,e,f,g,h,i; wire [10:0] wx,wy,es;
    line_buffer_3x3 u_lb (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.pix_gray(gy),
        .pix_x(px),.pix_y(py),.win_valid(wv),.p00(a),.p01(b),.p02(c),.p10(d),.p11(e),.p12(f),
        .p20(g),.p21(h),.p22(i),.win_x(wx),.win_y(wy));
    sobel_edge u_se (.p00(a),.p01(b),.p02(c),.p10(d),.p11(e),.p12(f),.p20(g),.p21(h),.p22(i),
        .threshold(8'd40),.edge_det(ed),.strength(es));

    // LPR: plate pixel classifier
    wire is, bm, ca;
    wire [10:0] sx0=`IMG_W/10, sy0=`IMG_H/5, sx1=`IMG_W*9/10, sy1=`IMG_H*4/5;
    plate_pixel_classifier u_cls (.rgb565(dvp_dt),.edge_det(ed),.pix_x(px),.pix_y(py),
        .search_x0(sx0),.search_y0(sy0),.search_x1(sx1),.search_y1(sy1),
        .in_search(is),.blue_mask(bm),.candidate(ca));

    // LPR: projection locator (streaming rows + M9K cols, ALL in cmos_pclk)
    wire        pl_v;
    wire [10:0] pl_x0, pl_y0, pl_x1, pl_y1;
    wire [15:0] pl_sc;
    projection_locator u_pl (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.candidate(ca),
        .pix_x(px),.pix_y(py),.frame_start(fs),.frame_end(fe),
        .plate_valid(pl_v),.plate_x0(pl_x0),.plate_y0(pl_y0),.plate_x1(pl_x1),.plate_y1(pl_y1),
        .plate_score(pl_sc));

    // LPR: ROI tracker (in cmos_pclk now, NOT clk)
    wire        rv;
    wire [10:0] rx0, ry0, rx1, ry1;
    roi_tracker u_rt (.clk(cmos_pclk),.rst_n(reset_n),.plate_valid(pl_v),
        .plate_x0(pl_x0),.plate_y0(pl_y0),.plate_x1(pl_x1),.plate_y1(pl_y1),
        .stable_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1));

    // LPR: ROI binarizer
    wire ir, bn;
    roi_binarizer u_rb (.pix_valid(pv),.pix_gray(gy),.pix_x(px),.pix_y(py),
        .roi_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1),
        .fixed_threshold(8'd100),.threshold_mode(2'd0),.roi_mean_threshold(8'd0),
        .in_roi(ir),.binary(bn));

    // LPR: char segmenter (runs at frame_end)
    wire        cv;
    wire [10:0] c0a,c0b,c1a,c1b,c2a,c2b,c3a,c3b,c4a,c4b,c5a,c5b,c6a,c6b,cya,cyb;
    char_segmenter u_cs (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.binary(bn),
        .in_roi(ir),.pix_x(px),.pix_y(py),.frame_end(fe),
        .roi_valid(rv),.roi_x0(rx0),.roi_y0(ry0),.roi_x1(rx1),.roi_y1(ry1),
        .chars_valid(cv),.char0_x0(c0a),.char0_x1(c0b),.char1_x0(c1a),.char1_x1(c1b),
        .char2_x0(c2a),.char2_x1(c2b),.char3_x0(c3a),.char3_x1(c3b),.char4_x0(c4a),.char4_x1(c4b),
        .char5_x0(c5a),.char5_x1(c5b),.char6_x0(c6a),.char6_x1(c6b),.char_y0(cya),.char_y1(cyb));

    // --- N-1 frame char boxes → used by char_normalizer in frame N ---
    // Latch previous-frame char boxes at frame_end
    reg [10:0] pc0a,pc0b,pc1a,pc1b,pc2a,pc2b,pc3a,pc3b,pc4a,pc4b,pc5a,pc5b,pc6a,pc6b,pcya,pcyb;
    reg        pcv;  // previous chars_valid
    always @(posedge cmos_pclk or negedge reset_n) begin
        if (!reset_n) begin
            {pc0a,pc0b,pc1a,pc1b,pc2a,pc2b,pc3a,pc3b,pc4a,pc4b,pc5a,pc5b,pc6a,pc6b,pcya,pcyb} <= 0;
            pcv <= 0;
        end else if (fe && cv) begin
            {pc0a,pc0b,pc1a,pc1b,pc2a,pc2b,pc3a,pc3b,pc4a,pc4b,pc5a,pc5b,pc6a,pc6b,pcya,pcyb} <=
                {c0a,c0b,c1a,c1b,c2a,c2b,c3a,c3b,c4a,c4b,c5a,c5b,c6a,c6b,cya,cyb};
            pcv <= 1'b1;
        end
    end

    // OCR: char normalizer (streaming, uses PREVIOUS frame boxes)
    wire        nv;
    wire [2:0]  nci;
    wire [511:0] nb;
    char_normalizer u_cn (.clk(cmos_pclk),.rst_n(reset_n),.pix_valid(pv),.binary(bn),
        .pix_x(px),.pix_y(py),
        .char0_x0(pc0a),.char0_x1(pc0b),.char1_x0(pc1a),.char1_x1(pc1b),
        .char2_x0(pc2a),.char2_x1(pc2b),.char3_x0(pc3a),.char3_x1(pc3b),
        .char4_x0(pc4a),.char4_x1(pc4b),.char5_x0(pc5a),.char5_x1(pc5b),
        .char6_x0(pc6a),.char6_x1(pc6b),.char_y0(pcya),.char_y1(pcyb),
        .chars_valid(pcv),.frame_start(fs),.frame_end(fe),
        .norm_valid(nv),.norm_char_idx(nci),.norm_bits(nb));

    // OCR: controller
    wire        ocr_v;
    wire [47:0] ocr_a6;
    ocr_controller u_oc (.clk(cmos_pclk),.rst_n(reset_n),
        .norm_valid(nv),.norm_char_idx(nci),.norm_bits(nb),
        .result_valid(ocr_v),.result_ascii6(ocr_a6));

    // OCR: result stabilizer
    wire        stb_v;
    wire [47:0] stb_a6;
    result_stabilizer u_rs (.clk(cmos_pclk),.rst_n(reset_n),
        .result_valid(ocr_v),.result_ascii6(ocr_a6),
        .stable_valid(stb_v),.stable_ascii6(stb_a6));

    // ============================================================
    // CDC: cmos_pclk → VGA_DCLK for frame-rate overlay signals
    // ============================================================
    // ROI (4 fields)
    wire        roi_v_dst;
    wire [43:0] roi_d_dst;  // {rx0,ry0,rx1,ry1}
    cdc_toggle #(.DW(44)) u_cdc_roi (
        .src_clk(cmos_pclk),.src_rst_n(reset_n),.src_valid(rv),
        .src_data({rx0,ry0,rx1,ry1}),
        .dst_clk(VGA_DCLK),.dst_rst_n(reset_n),
        .dst_valid(roi_v_dst),.dst_data(roi_d_dst));
    wire [10:0] rx0_d=roi_d_dst[43:33], ry0_d=roi_d_dst[32:22];
    wire [10:0] rx1_d=roi_d_dst[21:11], ry1_d=roi_d_dst[10:0];

    // Char boxes + y0/y1 + chars_valid (16 fields × 11 bits = 176 bits)
    wire        chb_v_dst;
    wire [175:0] chb_d_dst;
    cdc_toggle #(.DW(176)) u_cdc_chb (
        .src_clk(cmos_pclk),.src_rst_n(reset_n),.src_valid(pcv),
        .src_data({pc0a,pc0b,pc1a,pc1b,pc2a,pc2b,pc3a,pc3b,pc4a,pc4b,pc5a,pc5b,pc6a,pc6b,pcya,pcyb}),
        .dst_clk(VGA_DCLK),.dst_rst_n(reset_n),
        .dst_valid(chb_v_dst),.dst_data(chb_d_dst));

    // Recognition result (49 bits: stable_valid + stable_ascii6)
    wire        res_v_dst;
    wire [48:0] res_d_dst;
    cdc_toggle #(.DW(49)) u_cdc_res (
        .src_clk(cmos_pclk),.src_rst_n(reset_n),.src_valid(stb_v),
        .src_data({stb_v, stb_a6}),
        .dst_clk(VGA_DCLK),.dst_rst_n(reset_n),
        .dst_valid(res_v_dst),.dst_data(res_d_dst));
    wire        stb_v_d = res_d_dst[48];
    wire [47:0] stb_a_d = res_d_dst[47:0];

    // ============================================================
    // VGA_DCLK domain — overlay + debug mux
    // ============================================================
    // Debug: VGA-level grayscale only (edge/binary/candidate NOT aligned with display)
    wire [7:0] gray_dbg = {vga_sr[7:3], vga_sr[7:2]};

    wire [7:0] ovr, ovg, ovb;
    overlay_renderer u_ov (.clk(VGA_DCLK),.rst_n(reset_n),
        .vga_r_in(vga_sr),.vga_g_in(vga_sg),.vga_b_in(vga_sb),
        .pix_x(vga_x),.pix_y(vga_y),.pix_valid(1'b1),
        .roi_valid(roi_v_dst),.roi_x0(rx0_d),.roi_y0(ry0_d),.roi_x1(rx1_d),.roi_y1(ry1_d),
        .chars_valid(chb_v_dst),
        .char0_x0(chb_d_dst[175:165]),.char0_x1(chb_d_dst[164:154]),
        .char1_x0(chb_d_dst[153:143]),.char1_x1(chb_d_dst[142:132]),
        .char2_x0(chb_d_dst[131:121]),.char2_x1(chb_d_dst[120:110]),
        .char3_x0(chb_d_dst[109:99]), .char3_x1(chb_d_dst[98:88]),
        .char4_x0(chb_d_dst[87:77]), .char4_x1(chb_d_dst[76:66]),
        .char5_x0(chb_d_dst[65:55]), .char5_x1(chb_d_dst[54:44]),
        .char6_x0(chb_d_dst[43:33]), .char6_x1(chb_d_dst[32:22]),
        .char_y0(chb_d_dst[21:11]), .char_y1(chb_d_dst[10:0]),
        .stable_ascii6(stb_a_d),.stable_valid(stb_v_d),
        .vga_r_out(ovr),.vga_g_out(ovg),.vga_b_out(ovb));

    debug_video_mux u_mux (.debug_mode(debug_mode),
        .vga_r_in(vga_sr),.vga_g_in(vga_sg),.vga_b_in(vga_sb),
        .gray(gray_dbg),.edge_det(1'b0),.binary(1'b0),.candidate(1'b0),
        .overlay_r(ovr),.overlay_g(ovg),.overlay_b(ovb),
        .vga_r_out(VGA_RED),.vga_g_out(VGA_GREEN),.vga_b_out(VGA_BLUE));
endmodule
