module rgb565_to_gray (
    input  wire [15:0] rgb565,
    output wire [7:0]  gray
);
    wire [7:0] r8;
    wire [7:0] g8;
    wire [7:0] b8;
    wire [8:0] y_sum;

    assign r8 = {rgb565[15:11], rgb565[15:13]};
    assign g8 = {rgb565[10:5],  rgb565[10:9]};
    assign b8 = {rgb565[4:0],   rgb565[4:2]};

    assign y_sum = {1'b0, (r8 >> 2)} + {1'b0, (g8 >> 1)} + {1'b0, (b8 >> 3)};
    assign gray = y_sum[7:0];
endmodule
