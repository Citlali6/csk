`timescale 1ns/1ps
module tb_char_normalizer_seq;
    reg clk,rst_n,pix_valid,binary;
    reg [10:0] pix_x,pix_y;
    reg [10:0] c0x0,c0x1,c1x0,c1x1,c2x0,c2x1,c3x0,c3x1,c4x0,c4x1,c5x0,c5x1,c6x0,c6x1;
    reg [10:0] cy0,cy1;
    reg chars_valid, frame_start, frame_end, norm_ack;
    wire norm_valid;
    wire [2:0] norm_char_idx;
    wire [511:0] norm_bits;

    char_normalizer dut (.clk(clk),.rst_n(rst_n),.pix_valid(pix_valid),.binary(binary),
        .pix_x(pix_x),.pix_y(pix_y),
        .char0_x0(c0x0),.char0_x1(c0x1),.char1_x0(c1x0),.char1_x1(c1x1),
        .char2_x0(c2x0),.char2_x1(c2x1),.char3_x0(c3x0),.char3_x1(c3x1),
        .char4_x0(c4x0),.char4_x1(c4x1),.char5_x0(c5x0),.char5_x1(c5x1),
        .char6_x0(c6x0),.char6_x1(c6x1),.char_y0(cy0),.char_y1(cy1),
        .chars_valid(chars_valid),.frame_start(frame_start),.frame_end(frame_end),
        .norm_ack(norm_ack),.norm_valid(norm_valid),.norm_char_idx(norm_char_idx),
        .norm_bits(norm_bits));

    always #5 clk=~clk;

    reg [6:0] seen;
    reg       norm_valid_d1, ack_pending, frame2_inject, frame2_active;
    integer   frame2_pix_y;
    initial begin
        clk=0;rst_n=0;pix_valid=0;binary=0;pix_x=0;pix_y=0;
        c0x0=120;c0x1=155; c1x0=166;c1x1=200; c2x0=231;c2x1=265;
        c3x0=276;c3x1=310; c4x0=321;c4x1=355; c5x0=366;c5x1=400;
        c6x0=411;c6x1=445; cy0=200;cy1=299;
        chars_valid=0; frame_start=0; frame_end=0; norm_ack=0;
        seen=0; norm_valid_d1=0; ack_pending=0; frame2_inject=0; frame2_active=0;
        #20 rst_n=1; #20;

        // =====================================================
        // Frame 1: normal accumulation + readout
        // =====================================================
        frame_start=1; #10; frame_start=0;
        repeat(600) @(posedge clk); // clear RAM

        // Drive Frame 1 pixels
        chars_valid=1;
        for (pix_y=0; pix_y<300; pix_y=pix_y+1) begin
            for (pix_x=0; pix_x<500; pix_x=pix_x+1) begin
                pix_valid=1;
                binary = (pix_y>=cy0 && pix_y<=cy1) &&
                         ((pix_x>=c0x0&&pix_x<=c0x1) || (pix_x>=c1x0&&pix_x<=c1x1) ||
                          (pix_x>=c2x0&&pix_x<=c2x1) || (pix_x>=c3x0&&pix_x<=c3x1) ||
                          (pix_x>=c4x0&&pix_x<=c4x1) || (pix_x>=c5x0&&pix_x<=c5x1) ||
                          (pix_x>=c6x0&&pix_x<=c6x1));
                #10;
            end
        end
        pix_valid=0; chars_valid=0;

        // Frame 1 readout starts
        frame_end=1; #10; frame_end=0;

        // Clock loop: handle Frame 1 readout, inject Frame 2, verify Frame 2
        repeat(200000) @(posedge clk) begin
            // Pulse detection
            if (norm_valid && norm_valid_d1) begin
                $display("FAIL: norm_valid is not a one-cycle pulse");
                $finish;
            end

            if (norm_valid && !norm_valid_d1) begin
                // Duplicate check (only for frame currently active)
                if (!frame2_inject && seen[norm_char_idx]) begin
                    $display("FAIL: duplicate norm_valid for char %0d", norm_char_idx);
                    $finish;
                end
                if (frame2_active) begin
                    $display("  Frame2 norm_valid: char=%0d bits[0]=%b bits[511]=%b",
                        norm_char_idx, norm_bits[0], norm_bits[511]);
                end else begin
                    $display("  Frame1 norm_valid: char=%0d bits[0]=%b bits[511]=%b",
                        norm_char_idx, norm_bits[0], norm_bits[511]);
                end
                if (frame2_active) seen[norm_char_idx] = 1; // track Frame 2 chars
                ack_pending = 1;

                // After Frame 1 char 1 acked, inject Frame 2 (first time only)
                if (!frame2_active && norm_char_idx == 1 && !frame2_inject) begin
                    frame2_inject = 1;
                end
            end

            // Drive ack
            if (ack_pending && !norm_valid) begin
                norm_ack <= 1;
                ack_pending = 0;
                // After acking char 1 of Frame 1, inject Frame 2
                if (frame2_inject && !frame2_active) begin
                    frame2_active = 1;
                end
            end else begin
                norm_ack <= 0;
            end

            norm_valid_d1 = norm_valid;

            // Inject Frame 2: frame_start during Frame 1 readout (between char 1 ack)
            if (frame2_inject && frame2_active && !ack_pending && !norm_valid) begin
                $display("  Injecting Frame2 frame_start during Frame1 readout");
                frame2_inject = 0;
                seen = 0;
                frame_start = 1; #10; frame_start = 0;
                // Wait for clear to complete
                repeat(600) @(posedge clk);

                // Drive Frame 2 pixels
                chars_valid = 1;
                for (frame2_pix_y = 0; frame2_pix_y < 300; frame2_pix_y = frame2_pix_y + 1) begin
                    for (pix_x = 0; pix_x < 500; pix_x = pix_x + 1) begin
                        pix_valid = 1;
                        binary = (frame2_pix_y >= cy0 && frame2_pix_y <= cy1) &&
                                 ((pix_x >= c0x0 && pix_x <= c0x1) || (pix_x >= c1x0 && pix_x <= c1x1) ||
                                  (pix_x >= c2x0 && pix_x <= c2x1) || (pix_x >= c3x0 && pix_x <= c3x1) ||
                                  (pix_x >= c4x0 && pix_x <= c4x1) || (pix_x >= c5x0 && pix_x <= c5x1) ||
                                  (pix_x >= c6x0 && pix_x <= c6x1));
                        #10;
                    end
                end
                pix_valid = 0; chars_valid = 0;

                // Frame 2 frame_end
                frame_end = 1; #10; frame_end = 0;
            end

            // Frame 2 completion check
            if (frame2_active && seen == 7'b1111111 && !norm_valid && !ack_pending) begin
                $display("  Frame2 all 7 chars seen (0:%0d 1:%0d 2:%0d 3:%0d 4:%0d 5:%0d 6:%0d)",
                    seen[0],seen[1],seen[2],seen[3],seen[4],seen[5],seen[6]);
                $display("PASS tb_char_normalizer_seq (frame abort + reacquire)");
                $finish;
            end
        end
        $display("FAIL: timeout (seen=%b)", seen);
        $finish;
    end
endmodule
