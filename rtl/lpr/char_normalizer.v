module char_normalizer (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire binary,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    // Char boxes from PREVIOUS frame (latched at last frame_end)
    input  wire [10:0] char0_x0, input wire [10:0] char0_x1,
    input  wire [10:0] char1_x0, input wire [10:0] char1_x1,
    input  wire [10:0] char2_x0, input wire [10:0] char2_x1,
    input  wire [10:0] char3_x0, input wire [10:0] char3_x1,
    input  wire [10:0] char4_x0, input wire [10:0] char4_x1,
    input  wire [10:0] char5_x0, input wire [10:0] char5_x1,
    input  wire [10:0] char6_x0, input wire [10:0] char6_x1,
    input  wire [10:0] char_y0,
    input  wire [10:0] char_y1,
    input  wire chars_valid,   // these boxes are valid for THIS frame
    input  wire frame_start,
    input  wire frame_end,
    output reg  norm_valid,
    // Sequential output: one character's 512-bit bitmap at a time
    output reg  [2:0]  norm_char_idx,
    output reg  [511:0] norm_bits
);
    // Architecture per Codex P0-3:
    // - Uses PREVIOUS frame char boxes to sample CURRENT frame pixels
    // - 7 character BRAMs, cleared at frame_start
    // - Sequential readout after frame_end
    // - Output one 512-bit char at a time (not 7 parallel)

    // BRAMs: 512×1 each, M9K inferred
    (* ramstyle = "M9K" *) reg [0:0] ram_0 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_1 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_2 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_3 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_4 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_5 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_6 [0:511];

    // Bresenham: col_phase += 16, when >= char_width → col++
    wire [10:0] cw0=char0_x1-char0_x0+1, cw1=char1_x1-char1_x0+1;
    wire [10:0] cw2=char2_x1-char2_x0+1, cw3=char3_x1-char3_x0+1;
    wire [10:0] cw4=char4_x1-char4_x0+1, cw5=char5_x1-char5_x0+1;
    wire [10:0] cw6=char6_x1-char6_x0+1;
    wire [10:0] ch_v=char_y1-char_y0+1;

    wire in_cy = (pix_y >= char_y0) && (pix_y <= char_y1);
    wire in_c0=chars_valid&&in_cy&&(pix_x>=char0_x0)&&(pix_x<=char0_x1);
    wire in_c1=chars_valid&&in_cy&&(pix_x>=char1_x0)&&(pix_x<=char1_x1);
    wire in_c2=chars_valid&&in_cy&&(pix_x>=char2_x0)&&(pix_x<=char2_x1);
    wire in_c3=chars_valid&&in_cy&&(pix_x>=char3_x0)&&(pix_x<=char3_x1);
    wire in_c4=chars_valid&&in_cy&&(pix_x>=char4_x0)&&(pix_x<=char4_x1);
    wire in_c5=chars_valid&&in_cy&&(pix_x>=char5_x0)&&(pix_x<=char5_x1);
    wire in_c6=chars_valid&&in_cy&&(pix_x>=char6_x0)&&(pix_x<=char6_x1);

    // Write enables (pixel in box, binary=1, row/col in bounds)
    reg [3:0] col_0, col_1, col_2, col_3, col_4, col_5, col_6;
    reg [4:0] row_line;
    reg [10:0] col_err_0, col_err_1, col_err_2, col_err_3, col_err_4, col_err_5, col_err_6;
    reg [10:0] row_err, prev_y;
    reg [3:0] rd_state; // 0=accum, 1=readout
    reg [2:0] rd_char;
    reg [8:0] rd_addr;
    reg [511:0] rd_bits;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
            row_line<=0;
            col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
            col_err_4<=0;col_err_5<=0;col_err_6<=0;
            row_err<=0; prev_y<=0;
            rd_state<=0; rd_char<=0; rd_addr<=0; rd_bits<=512'd0;
            norm_valid<=0; norm_char_idx<=0; norm_bits<=512'd0;
        end else begin
            norm_valid <= 1'b0;

            case (rd_state)
                0: begin // Accumulation
                    if (chars_valid && pix_valid && in_cy) begin
                        if (pix_y != prev_y) begin
                            prev_y<=pix_y;
                            row_err<=row_err+11'd32;
                            if (row_err+11'd32>=ch_v) begin
                                row_err<=row_err+11'd32-ch_v;
                                if (row_line<31) row_line<=row_line+1;
                            end
                            col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
                            col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
                            col_err_4<=0;col_err_5<=0;col_err_6<=0;
                        end else begin
                            if (in_c0) begin col_err_0<=col_err_0+11'd16;
                                if (col_err_0+11'd16>=cw0) begin col_err_0<=col_err_0+11'd16-cw0; if(col_0<15)col_0<=col_0+1; end
                            end
                            if (in_c1) begin col_err_1<=col_err_1+11'd16;
                                if (col_err_1+11'd16>=cw1) begin col_err_1<=col_err_1+11'd16-cw1; if(col_1<15)col_1<=col_1+1; end
                            end
                            if (in_c2) begin col_err_2<=col_err_2+11'd16;
                                if (col_err_2+11'd16>=cw2) begin col_err_2<=col_err_2+11'd16-cw2; if(col_2<15)col_2<=col_2+1; end
                            end
                            if (in_c3) begin col_err_3<=col_err_3+11'd16;
                                if (col_err_3+11'd16>=cw3) begin col_err_3<=col_err_3+11'd16-cw3; if(col_3<15)col_3<=col_3+1; end
                            end
                            if (in_c4) begin col_err_4<=col_err_4+11'd16;
                                if (col_err_4+11'd16>=cw4) begin col_err_4<=col_err_4+11'd16-cw4; if(col_4<15)col_4<=col_4+1; end
                            end
                            if (in_c5) begin col_err_5<=col_err_5+11'd16;
                                if (col_err_5+11'd16>=cw5) begin col_err_5<=col_err_5+11'd16-cw5; if(col_5<15)col_5<=col_5+1; end
                            end
                            if (in_c6) begin col_err_6<=col_err_6+11'd16;
                                if (col_err_6+11'd16>=cw6) begin col_err_6<=col_err_6+11'd16-cw6; if(col_6<15)col_6<=col_6+1; end
                            end
                        end
                    end
                    // Write to BRAMs
                    if (pix_valid && binary) begin
                        if (in_c0 && col_0<16 && row_line<32) ram_0[row_line*16+col_0]<=1'b1;
                        if (in_c1 && col_1<16 && row_line<32) ram_1[row_line*16+col_1]<=1'b1;
                        if (in_c2 && col_2<16 && row_line<32) ram_2[row_line*16+col_2]<=1'b1;
                        if (in_c3 && col_3<16 && row_line<32) ram_3[row_line*16+col_3]<=1'b1;
                        if (in_c4 && col_4<16 && row_line<32) ram_4[row_line*16+col_4]<=1'b1;
                        if (in_c5 && col_5<16 && row_line<32) ram_5[row_line*16+col_5]<=1'b1;
                        if (in_c6 && col_6<16 && row_line<32) ram_6[row_line*16+col_6]<=1'b1;
                    end

                    // Clear all BRAMs at frame_start
                    if (frame_start) begin
                        rd_state <= 3; // go to clear state
                        rd_char <= 0; rd_addr <= 0;
                    end else if (frame_end) begin
                        rd_state <= 1; rd_char <= 0; rd_addr <= 0;
                    end
                end

                3: begin // Clear all 7 BRAMs before new frame
                    ram_0[rd_addr] <= 1'b0; ram_1[rd_addr] <= 1'b0; ram_2[rd_addr] <= 1'b0;
                    ram_3[rd_addr] <= 1'b0; ram_4[rd_addr] <= 1'b0; ram_5[rd_addr] <= 1'b0;
                    ram_6[rd_addr] <= 1'b0;
                    if (rd_addr == 511) begin
                        rd_addr <= 0;
                        rd_state <= 0; // back to accumulation
                        col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
                        row_line<=0; row_err<=0; prev_y<=0;
                        col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
                        col_err_4<=0;col_err_5<=0;col_err_6<=0;
                    end else begin
                        rd_addr <= rd_addr + 1;
                    end
                end

                1: begin // Readout: sequential from BRAMs, output one char at a time
                    case (rd_char)
                        0: rd_bits[rd_addr] <= ram_0[rd_addr];
                        1: rd_bits[rd_addr] <= ram_1[rd_addr];
                        2: rd_bits[rd_addr] <= ram_2[rd_addr];
                        3: rd_bits[rd_addr] <= ram_3[rd_addr];
                        4: rd_bits[rd_addr] <= ram_4[rd_addr];
                        5: rd_bits[rd_addr] <= ram_5[rd_addr];
                        6: rd_bits[rd_addr] <= ram_6[rd_addr];
                    endcase

                    if (rd_addr == 511) begin
                        norm_bits <= rd_bits;
                        norm_char_idx <= rd_char;
                        norm_valid <= 1'b1;
                        rd_addr <= 0;
                        if (rd_char == 6) begin
                            rd_state <= 0;
                        end else begin
                            rd_char <= rd_char + 1;
                        end
                    end else begin
                        rd_addr <= rd_addr + 1;
                    end
                end

                default: rd_state <= 0;
            endcase
        end
    end
endmodule
