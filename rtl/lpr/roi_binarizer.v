module roi_binarizer (
    input  wire        pix_valid,
    input  wire [7:0]  pix_gray,
    input  wire [10:0] pix_x,
    input  wire [10:0] pix_y,
    input  wire        roi_valid,
    input  wire [10:0] roi_x0,
    input  wire [10:0] roi_y0,
    input  wire [10:0] roi_x1,
    input  wire [10:0] roi_y1,
    input  wire [7:0]  fixed_threshold,
    output wire        in_roi,
    output wire        binary
);
    assign in_roi = roi_valid &&
                    (pix_x >= roi_x0) && (pix_x <= roi_x1) &&
                    (pix_y >= roi_y0) && (pix_y <= roi_y1);

    // Characters are darker than the plate background (white text on blue)
    assign binary = pix_valid && in_roi && (pix_gray < fixed_threshold);
endmodule
