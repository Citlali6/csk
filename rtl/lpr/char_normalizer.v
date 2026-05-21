module char_normalizer (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire binary,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    input  wire [10:0] char0_x0, input wire [10:0] char0_x1,
    input  wire [10:0] char1_x0, input wire [10:0] char1_x1,
    input  wire [10:0] char2_x0, input wire [10:0] char2_x1,
    input  wire [10:0] char3_x0, input wire [10:0] char3_x1,
    input  wire [10:0] char4_x0, input wire [10:0] char4_x1,
    input  wire [10:0] char5_x0, input wire [10:0] char5_x1,
    input  wire [10:0] char6_x0, input wire [10:0] char6_x1,
    input  wire [10:0] char_y0,
    input  wire [10:0] char_y1,
    input  wire chars_valid,
    input  wire frame_end,
    output reg  norm_valid,
    output reg  [511:0] norm_bits_0,
    output reg  [511:0] norm_bits_1,
    output reg  [511:0] norm_bits_2,
    output reg  [511:0] norm_bits_3,
    output reg  [511:0] norm_bits_4,
    output reg  [511:0] norm_bits_5,
    output reg  [511:0] norm_bits_6
);
    // Use inferred Block RAM for 7 character accumulators.
    // Each is 512×1, simple-dual-port RAM.
    // Write port: when pixel hits char box, compute address, write 1.
    // Read port: sequential readout at frame_end.

    // Bresenham column tracking (one per char, each uses only adders/comparators)
    reg [4:0]  col_0, col_1, col_2, col_3, col_4, col_5, col_6;
    reg [4:0]  row_line;
    reg [10:0] col_err_0, col_err_1, col_err_2, col_err_3, col_err_4, col_err_5, col_err_6;
    reg [10:0] row_err;
    reg [10:0] prev_y;

    wire [10:0] cw0 = char0_x1 - char0_x0 + 1;
    wire [10:0] cw1 = char1_x1 - char1_x0 + 1;
    wire [10:0] cw2 = char2_x1 - char2_x0 + 1;
    wire [10:0] cw3 = char3_x1 - char3_x0 + 1;
    wire [10:0] cw4 = char4_x1 - char4_x0 + 1;
    wire [10:0] cw5 = char5_x1 - char5_x0 + 1;
    wire [10:0] cw6 = char6_x1 - char6_x0 + 1;
    wire [10:0] ch_v = char_y1 - char_y0 + 1;

    wire in_cy = (pix_y >= char_y0) && (pix_y <= char_y1);
    wire in_c0 = chars_valid && in_cy && (pix_x >= char0_x0) && (pix_x <= char0_x1);
    wire in_c1 = chars_valid && in_cy && (pix_x >= char1_x0) && (pix_x <= char1_x1);
    wire in_c2 = chars_valid && in_cy && (pix_x >= char2_x0) && (pix_x <= char2_x1);
    wire in_c3 = chars_valid && in_cy && (pix_x >= char3_x0) && (pix_x <= char3_x1);
    wire in_c4 = chars_valid && in_cy && (pix_x >= char4_x0) && (pix_x <= char4_x1);
    wire in_c5 = chars_valid && in_cy && (pix_x >= char5_x0) && (pix_x <= char5_x1);
    wire in_c6 = chars_valid && in_cy && (pix_x >= char6_x0) && (pix_x <= char6_x1);

    // Write enables and addresses for each char RAM
    wire we_0 = pix_valid && in_c0 && binary && (col_0 < 16) && (row_line < 32);
    wire we_1 = pix_valid && in_c1 && binary && (col_1 < 16) && (row_line < 32);
    wire we_2 = pix_valid && in_c2 && binary && (col_2 < 16) && (row_line < 32);
    wire we_3 = pix_valid && in_c3 && binary && (col_3 < 16) && (row_line < 32);
    wire we_4 = pix_valid && in_c4 && binary && (col_4 < 16) && (row_line < 32);
    wire we_5 = pix_valid && in_c5 && binary && (col_5 < 16) && (row_line < 32);
    wire we_6 = pix_valid && in_c6 && binary && (col_6 < 16) && (row_line < 32);
    wire [8:0] waddr_0 = row_line * 16 + col_0;
    wire [8:0] waddr_1 = row_line * 16 + col_1;
    wire [8:0] waddr_2 = row_line * 16 + col_2;
    wire [8:0] waddr_3 = row_line * 16 + col_3;
    wire [8:0] waddr_4 = row_line * 16 + col_4;
    wire [8:0] waddr_5 = row_line * 16 + col_5;
    wire [8:0] waddr_6 = row_line * 16 + col_6;

    // Inferred BRAMs: 512×1 each
    reg ram_0 [0:511]; reg ram_1 [0:511];
    reg ram_2 [0:511]; reg ram_3 [0:511];
    reg ram_4 [0:511]; reg ram_5 [0:511];
    reg ram_6 [0:511];

    always @(posedge clk) begin
        if (we_0) ram_0[waddr_0] <= 1'b1;
        if (we_1) ram_1[waddr_1] <= 1'b1;
        if (we_2) ram_2[waddr_2] <= 1'b1;
        if (we_3) ram_3[waddr_3] <= 1'b1;
        if (we_4) ram_4[waddr_4] <= 1'b1;
        if (we_5) ram_5[waddr_5] <= 1'b1;
        if (we_6) ram_6[waddr_6] <= 1'b1;
    end

    // Bresenham trackers and readout FSM
    reg [9:0]  rd_addr;
    reg [2:0]  rd_state; // 0=accum, 1=readout 0..6
    reg [2:0]  rd_char;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            col_0 <= 0; col_1 <= 0; col_2 <= 0; col_3 <= 0;
            col_4 <= 0; col_5 <= 0; col_6 <= 0;
            row_line <= 0;
            col_err_0 <= 0; col_err_1 <= 0; col_err_2 <= 0; col_err_3 <= 0;
            col_err_4 <= 0; col_err_5 <= 0; col_err_6 <= 0;
            row_err <= 0;
            prev_y <= 0;
            norm_valid <= 1'b0;
            norm_bits_0 <= 512'd0; norm_bits_1 <= 512'd0; norm_bits_2 <= 512'd0;
            norm_bits_3 <= 512'd0; norm_bits_4 <= 512'd0; norm_bits_5 <= 512'd0;
            norm_bits_6 <= 512'd0;
            rd_addr <= 0; rd_state <= 0; rd_char <= 0;

        end else begin
            norm_valid <= 1'b0;

            case (rd_state)
                0: begin // Accumulation
                    if (chars_valid && pix_valid && in_cy) begin
                        // Row Bresenham: detect line change
                        if (pix_y != prev_y) begin
                            prev_y <= pix_y;
                            row_err <= row_err + 11'd32;
                            if (row_err + 11'd32 >= ch_v) begin
                                row_err <= row_err + 11'd32 - ch_v;
                                if (row_line < 31)
                                    row_line <= row_line + 1;
                            end
                            // Reset column trackers at each new line
                            col_0 <= 0; col_1 <= 0; col_2 <= 0; col_3 <= 0;
                            col_4 <= 0; col_5 <= 0; col_6 <= 0;
                            col_err_0 <= 0; col_err_1 <= 0; col_err_2 <= 0; col_err_3 <= 0;
                            col_err_4 <= 0; col_err_5 <= 0; col_err_6 <= 0;
                        end else begin
                            // Column Bresenham per character
                            if (in_c0) begin
                                col_err_0 <= col_err_0 + 11'd16;
                                if (col_err_0 + 11'd16 >= cw0) begin
                                    col_err_0 <= col_err_0 + 11'd16 - cw0;
                                    if (col_0 < 15) col_0 <= col_0 + 1;
                                end
                            end
                            if (in_c1) begin
                                col_err_1 <= col_err_1 + 11'd16;
                                if (col_err_1 + 11'd16 >= cw1) begin
                                    col_err_1 <= col_err_1 + 11'd16 - cw1;
                                    if (col_1 < 15) col_1 <= col_1 + 1;
                                end
                            end
                            if (in_c2) begin
                                col_err_2 <= col_err_2 + 11'd16;
                                if (col_err_2 + 11'd16 >= cw2) begin
                                    col_err_2 <= col_err_2 + 11'd16 - cw2;
                                    if (col_2 < 15) col_2 <= col_2 + 1;
                                end
                            end
                            if (in_c3) begin
                                col_err_3 <= col_err_3 + 11'd16;
                                if (col_err_3 + 11'd16 >= cw3) begin
                                    col_err_3 <= col_err_3 + 11'd16 - cw3;
                                    if (col_3 < 15) col_3 <= col_3 + 1;
                                end
                            end
                            if (in_c4) begin
                                col_err_4 <= col_err_4 + 11'd16;
                                if (col_err_4 + 11'd16 >= cw4) begin
                                    col_err_4 <= col_err_4 + 11'd16 - cw4;
                                    if (col_4 < 15) col_4 <= col_4 + 1;
                                end
                            end
                            if (in_c5) begin
                                col_err_5 <= col_err_5 + 11'd16;
                                if (col_err_5 + 11'd16 >= cw5) begin
                                    col_err_5 <= col_err_5 + 11'd16 - cw5;
                                    if (col_5 < 15) col_5 <= col_5 + 1;
                                end
                            end
                            if (in_c6) begin
                                col_err_6 <= col_err_6 + 11'd16;
                                if (col_err_6 + 11'd16 >= cw6) begin
                                    col_err_6 <= col_err_6 + 11'd16 - cw6;
                                    if (col_6 < 15) col_6 <= col_6 + 1;
                                end
                            end
                        end
                    end
                    if (frame_end) begin
                        rd_state <= 1;
                        rd_addr <= 0;
                        rd_char <= 0;
                    end
                end

                1: begin // Sequential readout from BRAMs
                    // Read one bit per cycle from each char RAM, pack into output regs
                    case (rd_char)
                        0: norm_bits_0[rd_addr] <= ram_0[rd_addr];
                        1: norm_bits_1[rd_addr] <= ram_1[rd_addr];
                        2: norm_bits_2[rd_addr] <= ram_2[rd_addr];
                        3: norm_bits_3[rd_addr] <= ram_3[rd_addr];
                        4: norm_bits_4[rd_addr] <= ram_4[rd_addr];
                        5: norm_bits_5[rd_addr] <= ram_5[rd_addr];
                        6: norm_bits_6[rd_addr] <= ram_6[rd_addr];
                    endcase

                    if (rd_char == 6 && rd_addr == 511) begin
                        rd_state <= 0;
                        norm_valid <= 1'b1;
                        // Reset for next frame
                        col_0 <= 0; col_1 <= 0; col_2 <= 0; col_3 <= 0;
                        col_4 <= 0; col_5 <= 0; col_6 <= 0;
                        row_line <= 0;
                        col_err_0 <= 0; col_err_1 <= 0; col_err_2 <= 0; col_err_3 <= 0;
                        col_err_4 <= 0; col_err_5 <= 0; col_err_6 <= 0;
                        row_err <= 0;
                        prev_y <= 0;
                    end else if (rd_addr == 511) begin
                        rd_addr <= 0;
                        rd_char <= rd_char + 1;
                    end else begin
                        rd_addr <= rd_addr + 1;
                    end
                end

                default: rd_state <= 0;
            endcase
        end
    end
endmodule
