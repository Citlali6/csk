module line_buffer_3x3 #(
    parameter IMG_W = 800,
    parameter COORD_W = 11
) (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_valid,
    input  wire [7:0] pix_gray,
    input  wire [COORD_W-1:0] pix_x,
    input  wire [COORD_W-1:0] pix_y,
    output reg  win_valid,
    output reg  [7:0] p00, output reg [7:0] p01, output reg [7:0] p02,
    output reg  [7:0] p10, output reg [7:0] p11, output reg [7:0] p12,
    output reg  [7:0] p20, output reg [7:0] p21, output reg [7:0] p22,
    output reg  [COORD_W-1:0] win_x,
    output reg  [COORD_W-1:0] win_y
);
    (* ramstyle = "M9K" *) reg [7:0] line_buf0 [0:IMG_W-1];
    (* ramstyle = "M9K" *) reg [7:0] line_buf1 [0:IMG_W-1];
    reg [7:0] tap0, tap1, tap2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            win_valid <= 1'b0;
            tap0 <= 8'd0; tap1 <= 8'd0; tap2 <= 8'd0;
            p00 <= 8'd0; p01 <= 8'd0; p02 <= 8'd0;
            p10 <= 8'd0; p11 <= 8'd0; p12 <= 8'd0;
            p20 <= 8'd0; p21 <= 8'd0; p22 <= 8'd0;
            win_x <= 0; win_y <= 0;
        end else begin
            if (pix_valid) begin
                tap0 <= pix_gray;
                tap1 <= line_buf0[pix_x];
                tap2 <= line_buf1[pix_x];

                line_buf0[pix_x] <= pix_gray;
                line_buf1[pix_x] <= tap1;

                p00 <= tap2; p01 <= p20; p02 <= p21;
                p10 <= tap1; p11 <= p10; p12 <= p11;
                p20 <= tap0; p21 <= p20; p22 <= p21;

                win_valid <= (pix_x >= 2) && (pix_y >= 2);
                win_x <= pix_x - 2;
                win_y <= pix_y - 2;
            end else begin
                win_valid <= 1'b0;
            end
        end
    end
endmodule
