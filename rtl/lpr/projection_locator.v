module projection_locator #(
    parameter IMG_W = 800, parameter IMG_H = 600, parameter COORD_W = 11,
    parameter ROW_THRESHOLD = 80, parameter COL_THRESHOLD = 10
) (
    input  wire clk, rst_n, pix_valid, candidate,
    input  wire [COORD_W-1:0] pix_x, pix_y,
    input  wire frame_start, frame_end,
    output reg  plate_valid,
    output reg  plate_update,  // single-cycle pulse at EVAL→CLEAR transition
    output reg  [COORD_W-1:0] plate_x0,plate_y0,plate_x1,plate_y1,
    output reg  [15:0] plate_score
);
    localparam CB = IMG_W/2, CAW = 9; // 400 bins
    localparam S_IDLE=0,S_ACCUM=1,S_SCAN=2,S_EVAL=3,S_CLEAR=4,S_DONE=5;
    reg [CAW-1:0] clr_idx;
    reg [2:0] st;

    // ---- Row streaming (no RAM) ----
    reg [9:0]  lc; reg ri; reg [COORD_W-1:0] rs,re,bs,be;
    reg [9:0]  ra,ba; reg [COORD_W-1:0] py_d1;

    // ---- Col histogram: distributed RAM, 400 bins × 10 bits ----
    reg [9:0] col_cnt [0:CB-1];
    reg [CAW-1:0] scan_idx;
    reg [9:0]  scan_dat;
    reg [CAW-1:0] cs,ce, bcs,bce;
    reg [15:0] ca, bca;
    reg        ci;

    wire [CAW-1:0] cbin = pix_x[COORD_W-1:1];

    always @(posedge clk) begin
        scan_dat <= col_cnt[scan_idx];
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st<=S_IDLE; plate_valid<=0; plate_update<=0;
            plate_x0<=0;plate_y0<=0;plate_x1<=0;plate_y1<=0;plate_score<=0;
            lc<=0;ri<=0;rs<=0;re<=0;ra<=0;bs<=0;be<=0;ba<=0;py_d1<=0;
            scan_idx<=0; cs<=0;ce<=0;ca<=0;bcs<=0;bce<=0;bca<=0;ci<=0;
            clr_idx<=0;
        end else begin
            case (st)
                S_IDLE: begin
                    plate_update<=0;
                    if (frame_start) begin
                        plate_valid<=0;
                        lc<=0;ri<=0;rs<=0;re<=0;ra<=0;bs<=0;be<=0;ba<=0;py_d1<=0;
                        st<=S_ACCUM;
                    end
                end

                S_ACCUM: begin
                    if (pix_valid && candidate)
                        col_cnt[cbin] <= col_cnt[cbin] + 10'd1;

                    if (pix_valid) begin
                        if (pix_y != py_d1) begin
                            if (lc >= ROW_THRESHOLD) begin
                                if (!ri) begin rs<=py_d1; ra<=lc; ri<=1; end
                                else begin ra<=ra+lc; re<=py_d1; end
                            end else if (ri) begin
                                if (re-rs > be-bs) begin bs<=rs; be<=re; ba<=ra; end
                                ri<=0;
                            end
                            py_d1<=pix_y; lc<=candidate?10'd1:10'd0;
                        end else if (candidate) begin
                            lc<=lc+10'd1;
                        end
                    end
                    if (frame_end) begin
                        if (ri && (py_d1-rs > be-bs)) begin bs<=rs; be<=py_d1; ba<=ra; end
                        scan_idx<=0; cs<=0;ce<=0;ca<=0;bcs<=0;bce<=0;bca<=0;ci<=0;
                        st<=S_SCAN;
                    end
                end

                S_SCAN: begin
                    // scan_dat has col_cnt[scan_idx] from previous cycle
                    if (scan_idx > 0) begin
                        if (scan_dat >= COL_THRESHOLD) begin
                            if (!ci) begin cs<=scan_idx-1; ca<=scan_dat; ci<=1; end
                            else begin ca<=ca+scan_dat; ce<=scan_idx-1; end
                        end else if (ci) begin
                            if (ce-cs > bce-bcs) begin bcs<=cs; bce<=ce; bca<=ca; end
                            ci<=0;
                        end
                    end
                    if (scan_idx == CB) begin
                        if (ci && ((scan_idx-1)-cs > bce-bcs)) begin bcs<=cs; bce<=scan_idx-1; bca<=ca; end
                        st<=S_EVAL;
                    end else begin
                        scan_idx<=scan_idx+1;
                    end
                end

                S_EVAL: begin
                    plate_y0<=bs; plate_y1<=be;
                    plate_x0<={bcs,1'b0}; plate_x1<={bce,1'b1};
                    plate_score<={6'd0,ba}+bca;
                    plate_valid<= (bce>=bcs && be>=bs && ((bce-bcs+1)*2>=120) && (be-bs+1>=30));
                    plate_update <= 1'b1;
                    clr_idx<=0; st<=S_CLEAR;
                end

                S_CLEAR: begin
                    col_cnt[clr_idx] <= 10'd0;
                    if (clr_idx == CB-1) begin clr_idx<=0; st<=S_DONE; end
                    else clr_idx <= clr_idx + 1;
                end

                S_DONE: st<=S_IDLE;
                default: st<=S_IDLE;
            endcase
        end
    end
endmodule
