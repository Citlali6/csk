module char_segmenter #(
    parameter COORD_W = 11
) (
    input  wire clk, rst_n,
    input  wire pix_valid, binary, in_roi,
    input  wire [COORD_W-1:0] pix_x, pix_y,
    input  wire frame_end,
    input  wire roi_valid,
    input  wire [COORD_W-1:0] roi_x0, roi_y0, roi_x1, roi_y1,
    output reg  chars_valid,
    output reg  [COORD_W-1:0] char0_x0, char0_x1,
    output reg  [COORD_W-1:0] char1_x0, char1_x1,
    output reg  [COORD_W-1:0] char2_x0, char2_x1,
    output reg  [COORD_W-1:0] char3_x0, char3_x1,
    output reg  [COORD_W-1:0] char4_x0, char4_x1,
    output reg  [COORD_W-1:0] char5_x0, char5_x1,
    output reg  [COORD_W-1:0] char6_x0, char6_x1,
    output reg  [COORD_W-1:0] char_y0, char_y1
);
    // Multi-cycle FSM to break the 65ns combinational path
    // Original math: char_w = (plate_w - 2*lm - 6*gap) / 7
    //                c0=roi_x0+lm, c1=c0+ch_w+gap,
    //                c2=c1+ch_w+gap+mid_gap (mid_gap=gap*2)
    //                c3=c2+ch_w+gap ... c6=c5+ch_w+gap
    localparam S_IDLE=0, S_CALC1=1, S_CALC2=2, S_DIV_WAIT=3, S_CALC3=4, S_POS1=5, S_POS2=6, S_COMMIT=7;
    reg [2:0] st;

    // Stage registers
    reg [COORD_W+3:0] pw;      // plate_w
    reg [COORD_W-1:0] lm_r, gp_r; // left_margin, gap
    reg [COORD_W+3:0] num_r;   // numerator = pw - 2*lm - 6*gap
    reg [COORD_W-1:0] chw_r;   // char_w = num_r / 7
    reg [COORD_W-1:0] c0r,c1r,c2r,c3r,c4r,c5r,c6r;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st<=S_IDLE; chars_valid<=0;
            char0_x0<=0;char0_x1<=0;char1_x0<=0;char1_x1<=0;
            char2_x0<=0;char2_x1<=0;char3_x0<=0;char3_x1<=0;
            char4_x0<=0;char4_x1<=0;char5_x0<=0;char5_x1<=0;
            char6_x0<=0;char6_x1<=0;char_y0<=0;char_y1<=0;
            pw<=0; lm_r<=0; gp_r<=0; num_r<=0; chw_r<=0;
            c0r<=0;c1r<=0;c2r<=0;c3r<=0;c4r<=0;c5r<=0;c6r<=0;
        end else begin
            case (st)
                S_IDLE: begin
                    chars_valid <= 0;
                    if (frame_end && roi_valid) begin
                        pw <= roi_x1 - roi_x0 + 1;
                        st <= S_CALC1;
                    end
                end

                S_CALC1: begin
                    // pw registered → compute lm, gap (simple shifts, minimal delay)
                    lm_r <= pw[COORD_W+3:4];            // pw / 16
                    gp_r <= {1'b0, pw[COORD_W+2:5]};    // pw / 32
                    st <= S_CALC2;
                end

                S_CALC2: begin
                    // lm_r, gp_r registered → compute numerator only
                    num_r <= pw - (lm_r << 1) - (gp_r * 11'd6);
                    st <= S_DIV_WAIT;
                end

                S_DIV_WAIT: begin
                    // extra cycle: let divider combinational logic propagate
                    // num_r is NOT reassigned here → stable during this cycle
                    st <= S_CALC3;
                end

                S_CALC3: begin
                    // num_r registered 2 cycles ago, divide by 7 now captures
                    chw_r <= num_r / 11'd7;
                    st <= S_POS1;
                end

                S_POS1: begin
                    // chw_r, lm_r, gp_r registered → c0, c1, c2 (simple chain)
                    c0r <= roi_x0 + lm_r;
                    c1r <= roi_x0 + lm_r + chw_r + gp_r;
                    c2r <= roi_x0 + lm_r + (chw_r << 1) + (gp_r << 2); // 2*chw+4*gap
                    st <= S_POS2;
                end

                S_POS2: begin
                    // c0r,c1r,c2r registered → c3,c4,c5,c6 (from c2r base)
                    c3r <= c2r + chw_r + gp_r;
                    c4r <= c2r + (chw_r << 1) + (gp_r << 1);  // c2+2*chw+2*gap
                    c5r <= c2r + (chw_r * 11'd3) + (gp_r * 11'd3);
                    c6r <= c2r + (chw_r << 2) + (gp_r << 2);  // c2+4*chw+4*gap
                    st <= S_COMMIT;
                end

                S_COMMIT: begin
                    char_y0 <= roi_y0; char_y1 <= roi_y1;
                    char0_x0 <= c0r;             char0_x1 <= c0r + chw_r - 1;
                    char1_x0 <= c1r;             char1_x1 <= c1r + chw_r - 1;
                    char2_x0 <= c2r;             char2_x1 <= c2r + chw_r - 1;
                    char3_x0 <= c3r;             char3_x1 <= c3r + chw_r - 1;
                    char4_x0 <= c4r;             char4_x1 <= c4r + chw_r - 1;
                    char5_x0 <= c5r;             char5_x1 <= c5r + chw_r - 1;
                    char6_x0 <= c6r;             char6_x1 <= c6r + chw_r - 1;
                    chars_valid <= 1'b1;
                    st <= S_IDLE;
                end

                default: st <= S_IDLE;
            endcase
        end
    end
endmodule
