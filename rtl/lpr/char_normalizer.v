module char_normalizer (
    input  wire clk, rst_n,
    input  wire pix_valid, binary,
    input  wire [10:0] pix_x, pix_y,
    input  wire [10:0] char0_x0, char0_x1, char1_x0, char1_x1,
    input  wire [10:0] char2_x0, char2_x1, char3_x0, char3_x1,
    input  wire [10:0] char4_x0, char4_x1, char5_x0, char5_x1,
    input  wire [10:0] char6_x0, char6_x1,
    input  wire [10:0] char_y0, char_y1,
    input  wire chars_valid,    // level: boxes valid for this frame
    input  wire frame_start, frame_end,
    input  wire norm_ack,        // ocr_controller accepted last char, send next
    output reg  norm_valid,      // single-cycle pulse: one char ready
    output reg  [2:0]  norm_char_idx,
    output reg  [511:0] norm_bits
);
    // norm_valid protocol: asserted for exactly 1 cycle, then waits for norm_ack.
    // norm_ack from ocr_controller triggers next char readout or return to idle.
    // 7 BRAMs, cleared at frame_start, sequential single-char output with ack
    (* ramstyle = "M9K" *) reg [0:0] ram_0 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_1 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_2 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_3 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_4 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_5 [0:511];
    (* ramstyle = "M9K" *) reg [0:0] ram_6 [0:511];

    wire [10:0] cw0=char0_x1-char0_x0+1, cw1=char1_x1-char1_x0+1;
    wire [10:0] cw2=char2_x1-char2_x0+1, cw3=char3_x1-char3_x0+1;
    wire [10:0] cw4=char4_x1-char4_x0+1, cw5=char5_x1-char5_x0+1;
    wire [10:0] cw6=char6_x1-char6_x0+1, ch_v=char_y1-char_y0+1;
    wire in_cy=(pix_y>=char_y0)&&(pix_y<=char_y1);
    wire in_c0=chars_valid&&in_cy&&(pix_x>=char0_x0)&&(pix_x<=char0_x1);
    wire in_c1=chars_valid&&in_cy&&(pix_x>=char1_x0)&&(pix_x<=char1_x1);
    wire in_c2=chars_valid&&in_cy&&(pix_x>=char2_x0)&&(pix_x<=char2_x1);
    wire in_c3=chars_valid&&in_cy&&(pix_x>=char3_x0)&&(pix_x<=char3_x1);
    wire in_c4=chars_valid&&in_cy&&(pix_x>=char4_x0)&&(pix_x<=char4_x1);
    wire in_c5=chars_valid&&in_cy&&(pix_x>=char5_x0)&&(pix_x<=char5_x1);
    wire in_c6=chars_valid&&in_cy&&(pix_x>=char6_x0)&&(pix_x<=char6_x1);

    reg [3:0] col_0,col_1,col_2,col_3,col_4,col_5,col_6;
    reg [4:0] row_line;
    reg [10:0] col_err_0,col_err_1,col_err_2,col_err_3,col_err_4,col_err_5,col_err_6;
    reg [10:0] row_err, prev_y;
    reg [3:0] st; // 0=accum, 1=clear RAM, 2=readout idle, 3=readout, 4=norm_valid pulse, 5=wait ack
    reg [2:0] rd_char;
    reg [8:0] rd_addr;
    reg        rd_done; // extra pipeline stage for last-bit safety

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
            row_line<=0;
            col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
            col_err_4<=0;col_err_5<=0;col_err_6<=0;
            row_err<=0;prev_y<=0;
            st<=0; rd_char<=0; rd_addr<=0; rd_done<=0;
            norm_valid<=0; norm_char_idx<=0; norm_bits<=512'd0;
        end else begin
            norm_valid <= 1'b0;
            rd_done <= 1'b0;

            case (st)
                0: begin // Accumulation
                    if (chars_valid && pix_valid && in_cy) begin
                        if (pix_y!=prev_y) begin
                            prev_y<=pix_y; row_err<=row_err+11'd32;
                            if (row_err+11'd32>=ch_v) begin row_err<=row_err+11'd32-ch_v; if(row_line<31)row_line<=row_line+1; end
                            col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
                            col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
                            col_err_4<=0;col_err_5<=0;col_err_6<=0;
                        end else begin
                            if(in_c0)begin col_err_0<=col_err_0+11'd16; if(col_err_0+11'd16>=cw0)begin col_err_0<=col_err_0+11'd16-cw0; if(col_0<15)col_0<=col_0+1; end end
                            if(in_c1)begin col_err_1<=col_err_1+11'd16; if(col_err_1+11'd16>=cw1)begin col_err_1<=col_err_1+11'd16-cw1; if(col_1<15)col_1<=col_1+1; end end
                            if(in_c2)begin col_err_2<=col_err_2+11'd16; if(col_err_2+11'd16>=cw2)begin col_err_2<=col_err_2+11'd16-cw2; if(col_2<15)col_2<=col_2+1; end end
                            if(in_c3)begin col_err_3<=col_err_3+11'd16; if(col_err_3+11'd16>=cw3)begin col_err_3<=col_err_3+11'd16-cw3; if(col_3<15)col_3<=col_3+1; end end
                            if(in_c4)begin col_err_4<=col_err_4+11'd16; if(col_err_4+11'd16>=cw4)begin col_err_4<=col_err_4+11'd16-cw4; if(col_4<15)col_4<=col_4+1; end end
                            if(in_c5)begin col_err_5<=col_err_5+11'd16; if(col_err_5+11'd16>=cw5)begin col_err_5<=col_err_5+11'd16-cw5; if(col_5<15)col_5<=col_5+1; end end
                            if(in_c6)begin col_err_6<=col_err_6+11'd16; if(col_err_6+11'd16>=cw6)begin col_err_6<=col_err_6+11'd16-cw6; if(col_6<15)col_6<=col_6+1; end end
                        end
                    end
                    if(pix_valid&&binary)begin
                        if(in_c0&&col_0<16&&row_line<32)ram_0[row_line*16+col_0]<=1'b1;
                        if(in_c1&&col_1<16&&row_line<32)ram_1[row_line*16+col_1]<=1'b1;
                        if(in_c2&&col_2<16&&row_line<32)ram_2[row_line*16+col_2]<=1'b1;
                        if(in_c3&&col_3<16&&row_line<32)ram_3[row_line*16+col_3]<=1'b1;
                        if(in_c4&&col_4<16&&row_line<32)ram_4[row_line*16+col_4]<=1'b1;
                        if(in_c5&&col_5<16&&row_line<32)ram_5[row_line*16+col_5]<=1'b1;
                        if(in_c6&&col_6<16&&row_line<32)ram_6[row_line*16+col_6]<=1'b1;
                    end
                    // frame_start during accum: clear RAMs for next frame
                    // frame_end during accum: start readout
                    if(frame_start)begin st<=1; rd_addr<=0; end
                    else if(frame_end)begin rd_char<=0; rd_addr<=0; st<=2; end
                end

                1: begin // Clear RAMs (512 cycles, during inter-frame blanking)
                    ram_0[rd_addr]<=1'b0;ram_1[rd_addr]<=1'b0;ram_2[rd_addr]<=1'b0;
                    ram_3[rd_addr]<=1'b0;ram_4[rd_addr]<=1'b0;ram_5[rd_addr]<=1'b0;
                    ram_6[rd_addr]<=1'b0;
                    if(rd_addr==511)begin rd_addr<=0; st<=0;
                        col_0<=0;col_1<=0;col_2<=0;col_3<=0;col_4<=0;col_5<=0;col_6<=0;
                        row_line<=0;row_err<=0;prev_y<=0;
                        col_err_0<=0;col_err_1<=0;col_err_2<=0;col_err_3<=0;
                        col_err_4<=0;col_err_5<=0;col_err_6<=0;
                    end else rd_addr<=rd_addr+1;
                    // If frame_end arrives during clear, go directly to readout
                    if(frame_end)begin rd_char<=0; rd_addr<=0; st<=2; end
                end

                2: begin // Readout idle → start reading char 0
                    if(frame_start)begin st<=1; rd_addr<=0; end
                    else begin st<=3; end
                end

                3: begin // Readout active: output one char bit-by-bit
                    if(frame_start)begin
                        st<=1; rd_addr<=0;
                    end else begin
                        case(rd_char)
                            0: norm_bits[rd_addr]<=ram_0[rd_addr];
                            1: norm_bits[rd_addr]<=ram_1[rd_addr];
                            2: norm_bits[rd_addr]<=ram_2[rd_addr];
                            3: norm_bits[rd_addr]<=ram_3[rd_addr];
                            4: norm_bits[rd_addr]<=ram_4[rd_addr];
                            5: norm_bits[rd_addr]<=ram_5[rd_addr];
                            6: norm_bits[rd_addr]<=ram_6[rd_addr];
                        endcase
                        if(rd_addr==511)begin
                            rd_done<=1;
                        end else begin
                            rd_addr<=rd_addr+1;
                        end
                    end
                end

                4: begin // Assert norm_valid for exactly 1 cycle
                    if(frame_start)begin
                        st<=1; rd_addr<=0;
                    end else begin
                        norm_valid<=1'b1;
                        norm_char_idx<=rd_char;
                        st<=5;
                    end
                end

                5: begin // Wait for norm_ack from ocr_controller
                    if(frame_start)begin
                        st<=1; rd_addr<=0;
                    end else if(norm_ack)begin
                        if(rd_char==6)begin st<=0; end
                        else begin rd_char<=rd_char+1; rd_addr<=0; st<=3; end
                    end
                end

                default: st<=0;
            endcase

            // rd_done pipeline: transition to pulse state (frame_start has priority)
            if(st==3 && rd_done && !frame_start) st<=4;
        end
    end
endmodule
