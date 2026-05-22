`timescale 1ns/1ps
module tb_roi_tracker;
    reg clk, rst_n, plate_update, plate_valid;
    reg [10:0] plate_x0,plate_y0,plate_x1,plate_y1;
    wire roi_valid;
    wire [10:0] roi_x0,roi_y0,roi_x1,roi_y1;

    roi_tracker dut (.clk(clk),.rst_n(rst_n),.plate_update(plate_update),.plate_valid(plate_valid),
        .plate_x0(plate_x0),.plate_y0(plate_y0),.plate_x1(plate_x1),.plate_y1(plate_y1),
        .roi_valid(roi_valid),.roi_x0(roi_x0),.roi_y0(roi_y0),.roi_x1(roi_x1),.roi_y1(roi_y1));

    always #5 clk=~clk;

    task send_detection;
        input [10:0] x0,y0,x1,y1;
        begin
            plate_x0=x0;plate_y0=y0;plate_x1=x1;plate_y1=y1;
            plate_valid=1; plate_update=1; #10; plate_update=0; #10;
        end
    endtask

    task send_miss;
        begin plate_valid=0; plate_update=1; #10; plate_update=0; #10; end
    endtask

    initial begin
        clk=0;rst_n=0;plate_update=0;plate_valid=0;plate_x0=0;plate_y0=0;plate_x1=0;plate_y1=0;
        #20 rst_n=1; #20;

        // 3 consecutive matching detections → stable
        send_detection(200,220,520,320); // frame 1
        send_detection(202,218,518,322); // frame 2: center within tolerance
        send_detection(198,222,522,318); // frame 3
        if(!roi_valid) begin $display("FAIL: not stable after 3 frames"); $finish; end
        $display("  stable after 3 frames: roi(%0d,%0d,%0d,%0d)",roi_x0,roi_y0,roi_x1,roi_y1);

        // 5 consecutive misses → clear
        send_miss; send_miss; send_miss; send_miss; send_miss;
        if(roi_valid) begin $display("FAIL: still stable after 5 misses"); $finish; end
        $display("  cleared after 5 misses ✓");

        // Re-acquire with 3 frames
        send_detection(200,220,520,320);
        send_detection(202,218,518,322);
        send_detection(198,222,522,318);
        if(!roi_valid) begin $display("FAIL: not stable after re-acquire"); $finish; end
        $display("  re-acquired ✓");

        // Test: plate_update with plate_valid=0 doesn't trigger stable
        // (already covered by miss test above)

        $display("PASS tb_roi_tracker"); $finish;
    end
endmodule
