`define IMG_W 800
`define IMG_H 600

task drive_pixel;
    input [15:0] rgb565;
    input [10:0] x;
    input [10:0] y;
    begin
        pix_rgb565 = rgb565;
        pix_x = x;
        pix_y = y;
        pix_valid = 1'b1;
        frame_start = (x == 0 && y == 0);
        frame_end = (x == `IMG_W-1 && y == `IMG_H-1);
        line_start = (x == 0);
        line_end = (x == `IMG_W-1);
        #10;
    end
endtask
