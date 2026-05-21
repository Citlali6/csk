module font_rom_cn_yu (
    input  wire [3:0] row,
    output reg  [15:0] bits
);
    always @(*) begin
        case (row)
            4'd0: bits = 16'h0180;
            4'd1: bits = 16'h6380;
            4'd2: bits = 16'h2240;
            4'd3: bits = 16'h07f0;
            4'd4: bits = 16'h1808;
            4'd5: bits = 16'hdf10;
            4'd6: bits = 16'h0950;
            4'd7: bits = 16'h0f50;
            4'd8: bits = 16'h2950;
            4'd9: bits = 16'h6f50;
            4'd10: bits = 16'h4950;
            4'd11: bits = 16'h4910;
            4'd12: bits = 16'h8b30;
            4'd13: bits = 16'h0000;
            4'd14: bits = 16'h0000;
            4'd15: bits = 16'h0000;
            default: bits = 16'h0000;
        endcase
    end
endmodule