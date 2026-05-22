`timescale 1ns/1ps
module tb_char_segmenter;
    reg clk,rst_n,pix_valid,binary,in_roi;
    reg [10:0] pix_x,pix_y;
    reg frame_end,roi_valid;
    reg [10:0] roi_x0,roi_y0,roi_x1,roi_y1;
    wire chars_valid;
    wire [10:0] char0_x0,char0_x1,char1_x0,char1_x1,char2_x0,char2_x1;
    wire [10:0] char3_x0,char3_x1,char4_x0,char4_x1,char5_x0,char5_x1;
    wire [10:0] char6_x0,char6_x1,char_y0,char_y1;
    reg cv_latch; // latch to catch 1-cycle chars_valid pulse
    always @(posedge clk) if(chars_valid) cv_latch<=1;

    char_segmenter dut (.clk(clk),.rst_n(rst_n),.pix_valid(pix_valid),.binary(binary),
        .in_roi(in_roi),.pix_x(pix_x),.pix_y(pix_y),.frame_end(frame_end),
        .roi_valid(roi_valid),.roi_x0(roi_x0),.roi_y0(roi_y0),.roi_x1(roi_x1),.roi_y1(roi_y1),
        .chars_valid(chars_valid),
        .char0_x0(char0_x0),.char0_x1(char0_x1),.char1_x0(char1_x0),.char1_x1(char1_x1),
        .char2_x0(char2_x0),.char2_x1(char2_x1),.char3_x0(char3_x0),.char3_x1(char3_x1),
        .char4_x0(char4_x0),.char4_x1(char4_x1),.char5_x0(char5_x0),.char5_x1(char5_x1),
        .char6_x0(char6_x0),.char6_x1(char6_x1),.char_y0(char_y0),.char_y1(char_y1));

    always #5 clk=~clk;
    initial begin
        clk=0;rst_n=0;pix_valid=0;binary=0;in_roi=0;pix_x=0;pix_y=0;frame_end=0;
        roi_valid=0;roi_x0=0;roi_y0=0;roi_x1=0;roi_y1=0;
        #20 rst_n=1; #20;
        roi_valid=1; roi_x0=100;roi_y0=200;roi_x1=449;roi_y1=299;
        @(negedge clk);
        frame_end=1; @(posedge clk); @(posedge clk); frame_end=0;
        // Wait for chars_valid pulse (FSM: 5 cycles to S_COMMIT)
        repeat(20) @(posedge clk);
        if(!cv_latch) begin $display("FAIL: chars_valid never pulsed"); $finish; end
        if(char0_x0<100||char6_x1>449) begin $display("FAIL: boxes outside roi"); $finish; end
        if(char1_x0<=char0_x1) begin $display("FAIL: overlap"); $finish; end
        $display("PASS tb_char_segmenter");
        $display("  c0:%0d-%0d c1:%0d-%0d c2:%0d-%0d",char0_x0,char0_x1,char1_x0,char1_x1,char2_x0,char2_x1);
        $display("  c3:%0d-%0d c4:%0d-%0d c5:%0d-%0d c6:%0d-%0d",char3_x0,char3_x1,char4_x0,char4_x1,char5_x0,char5_x1,char6_x0,char6_x1);
        $finish;
    end
endmodule
