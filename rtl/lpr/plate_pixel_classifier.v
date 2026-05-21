module plate_pixel_classifier (
    input  wire [15:0] rgb565,
    input  wire        edge_det,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    input  wire [10:0] search_x0,
    input  wire [10:0] search_y0,
    input  wire [10:0] search_x1,
    input  wire [10:0] search_y1,
    output wire        in_search,
    output wire        blue_mask,
    output wire        candidate
);
    wire [7:0] r8 = {rgb565[15:11], rgb565[15:13]};
    wire [7:0] g8 = {rgb565[10:5],  rgb565[10:9]};
    wire [7:0] b8 = {rgb565[4:0],   rgb565[4:2]};

    assign in_search = (pix_x >= search_x0) && (pix_x <= search_x1) &&
                       (pix_y >= search_y0) && (pix_y <= search_y1);

    assign blue_mask = (b8 > 8'd80) && (b8 > r8 + 8'd25) && (b8 > g8 + 8'd5);
    assign candidate = in_search && (blue_mask || edge_det);
endmodule
