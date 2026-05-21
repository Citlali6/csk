module pixel_counter #(
    parameter IMG_W = 800,
    parameter IMG_H = 600,
    parameter COORD_W = 11
) (
    input  wire clk,
    input  wire rst_n,
    input  wire pix_clken,
    input  wire frame_vsync,
    input  wire line_href,
    output reg  pix_valid,
    output reg  [COORD_W-1:0] pix_x,
    output reg  [COORD_W-1:0] pix_y,
    output reg  frame_start,
    output reg  frame_end,
    output reg  line_start,
    output reg  line_end
);
    // vsync rising edge detection
    reg vsync_d0, vsync_d1;
    wire vsync_rise, vsync_fall;

    assign vsync_rise = vsync_d0 & ~vsync_d1;
    assign vsync_fall = ~vsync_d0 & vsync_d1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vsync_d0 <= 1'b0;
            vsync_d1 <= 1'b0;
        end else begin
            vsync_d0 <= frame_vsync;
            vsync_d1 <= vsync_d0;
        end
    end

    // href edge detection for line boundaries
    reg href_d0, href_d1;
    wire href_rise, href_fall;

    assign href_rise = href_d0 & ~href_d1;
    assign href_fall = ~href_d0 & href_d1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            href_d0 <= 1'b0;
            href_d1 <= 1'b0;
        end else begin
            href_d0 <= line_href;
            href_d1 <= href_d0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pix_valid   <= 1'b0;
            pix_x       <= 0;
            pix_y       <= 0;
            frame_start <= 1'b0;
            frame_end   <= 1'b0;
            line_start  <= 1'b0;
            line_end    <= 1'b0;
        end else begin
            frame_start <= 1'b0;
            frame_end   <= 1'b0;
            line_start  <= 1'b0;
            line_end    <= 1'b0;

            if (vsync_rise) begin
                pix_x <= 0;
                pix_y <= 0;
                frame_start <= 1'b1;
                pix_valid <= 1'b0;
            end else if (vsync_fall) begin
                frame_end <= 1'b1;
                pix_valid <= 1'b0;
            end else if (line_href && pix_clken) begin
                pix_valid <= 1'b1;
                if (href_rise) begin
                    pix_x <= 0;
                    line_start <= 1'b1;
                end else begin
                    if (pix_x == IMG_W - 1) begin
                        pix_x <= 0;
                        line_end <= 1'b1;
                    end else begin
                        pix_x <= pix_x + 1;
                        if (pix_x == IMG_W - 2)
                            line_end <= 1'b1;
                    end
                    // increment y at end of each line
                    if (pix_x == IMG_W - 1)
                        pix_y <= pix_y + 1;
                end
            end else begin
                pix_valid <= 1'b0;
            end
        end
    end
endmodule
