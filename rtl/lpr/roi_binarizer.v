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
    input  wire [1:0]  threshold_mode,
    input  wire [7:0]  fixed_threshold,
    input  wire [7:0]  roi_mean_threshold,
    output wire        in_roi,
    output wire        binary
);
    assign in_roi = roi_valid &&
                    (pix_x >= roi_x0) && (pix_x <= roi_x1) &&
                    (pix_y >= roi_y0) && (pix_y <= roi_y1);

    // threshold_mode:
    //   0: fixed_threshold
    //   1: roi_mean_threshold (supplied externally)
    //   2,3: fixed_threshold (reserved)
    wire [7:0] effective_threshold;
    assign effective_threshold = (threshold_mode == 2'd1) ? roi_mean_threshold : fixed_threshold;

    assign binary = pix_valid && in_roi && (pix_gray < effective_threshold);
endmodule
