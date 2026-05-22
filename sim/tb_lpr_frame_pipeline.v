`timescale 1ns/1ps
module tb_lpr_frame_pipeline;
    reg clk, rst_n;
    // char_segmenter inputs
    reg pix_valid, binary, in_roi;
    reg [10:0] pix_x, pix_y;
    reg frame_end, roi_valid;
    reg [10:0] roi_x0, roi_y0, roi_x1, roi_y1;
    wire chars_valid;
    wire [10:0] c0x0,c0x1,c1x0,c1x1,c2x0,c2x1,c3x0,c3x1;
    wire [10:0] c4x0,c4x1,c5x0,c5x1,c6x0,c6x1,cy0,cy1;
    // char_normalizer I/O
    reg frame_start;
    wire norm_ack;
    wire norm_valid;
    wire [2:0] norm_char_idx;
    wire [511:0] norm_bits;
    // ocr_controller I/O
    wire result_valid;
    wire [47:0] result_ascii6;
    // result_stabilizer I/O
    wire stable_valid;
    wire [47:0] stable_ascii6;

    char_segmenter u_cs (.clk(clk),.rst_n(rst_n),.pix_valid(pix_valid),.binary(binary),
        .in_roi(in_roi),.pix_x(pix_x),.pix_y(pix_y),.frame_end(frame_end),
        .roi_valid(roi_valid),.roi_x0(roi_x0),.roi_y0(roi_y0),.roi_x1(roi_x1),.roi_y1(roi_y1),
        .chars_valid(chars_valid),
        .char0_x0(c0x0),.char0_x1(c0x1),.char1_x0(c1x0),.char1_x1(c1x1),
        .char2_x0(c2x0),.char2_x1(c2x1),.char3_x0(c3x0),.char3_x1(c3x1),
        .char4_x0(c4x0),.char4_x1(c4x1),.char5_x0(c5x0),.char5_x1(c5x1),
        .char6_x0(c6x0),.char6_x1(c6x1),.char_y0(cy0),.char_y1(cy1));

    char_normalizer u_cn (.clk(clk),.rst_n(rst_n),.pix_valid(pix_valid),.binary(binary),
        .pix_x(pix_x),.pix_y(pix_y),
        .char0_x0(c0x0),.char0_x1(c0x1),.char1_x0(c1x0),.char1_x1(c1x1),
        .char2_x0(c2x0),.char2_x1(c2x1),.char3_x0(c3x0),.char3_x1(c3x1),
        .char4_x0(c4x0),.char4_x1(c4x1),.char5_x0(c5x0),.char5_x1(c5x1),
        .char6_x0(c6x0),.char6_x1(c6x1),.char_y0(cy0),.char_y1(cy1),
        .chars_valid(chars_valid),.frame_start(frame_start),.frame_end(frame_end),
        .norm_ack(norm_ack),.norm_valid(norm_valid),.norm_char_idx(norm_char_idx),
        .norm_bits(norm_bits));

    ocr_controller u_oc (.clk(clk),.rst_n(rst_n),
        .norm_valid(norm_valid),.norm_char_idx(norm_char_idx),.norm_bits(norm_bits),
        .norm_ack(norm_ack),
        .result_valid(result_valid),.result_ascii6(result_ascii6));

    result_stabilizer u_rs (.clk(clk),.rst_n(rst_n),
        .result_valid(result_valid),.result_ascii6(result_ascii6),
        .stable_valid(stable_valid),.stable_ascii6(stable_ascii6));

    always #5 clk = ~clk;

    reg [6:0] seen;
    reg       norm_valid_d1, rv_latch, frame2_inject;
    reg       frame1_done, frame2_done;
    reg       norm_ack_d1;
    integer   py;
    initial begin
        clk=0;rst_n=0;pix_valid=0;binary=0;in_roi=0;pix_x=0;pix_y=0;
        frame_end=0;roi_valid=0;roi_x0=0;roi_y0=0;roi_x1=0;roi_y1=0;
        frame_start=0;
        seen=0;norm_valid_d1=0;rv_latch=0;frame2_inject=0;
        frame1_done=0;frame2_done=0;norm_ack_d1=0;
        #20 rst_n=1; #20;

        // =====================================================
        // Frame 1: normal accumulation + partial readout
        // =====================================================
        $display("=== Frame 1 start ===");
        roi_valid=1; roi_x0=100; roi_y0=200; roi_x1=449; roi_y1=299;

        // Trigger char_segmenter via frame_end
        @(negedge clk);
        frame_end=1; @(posedge clk); @(posedge clk); frame_end=0;

        // Wait for char_segmenter FSM (S_IDLE→...→S_COMMIT takes 7+ cycles)
        repeat(30) @(posedge clk);
        if (!chars_valid) begin
            // chars_valid was likely already pulsed; check if boxes look valid
            if (c0x0 < roi_x0 || c6x1 > roi_x1) begin
                $display("FAIL: char_segmenter boxes outside ROI");
                $finish;
            end
        end
        $display("  Frame1 char boxes: cs_done c0:%0d-%0d c6:%0d-%0d y:%0d-%0d",
            c0x0,c0x1,c6x0,c6x1,cy0,cy1);

        // Clear normalizer RAM
        frame_start=1; #10; frame_start=0;
        repeat(600) @(posedge clk);

        // Drive Frame 1 pixels (binary=1 inside char boxes)
        for (py=0; py<300; py=py+1) begin
            for (pix_x=0; pix_x<500; pix_x=pix_x+1) begin
                pix_valid=1; pix_y=py;
                binary = (py>=cy0 && py<=cy1) &&
                         ((pix_x>=c0x0&&pix_x<=c0x1) || (pix_x>=c1x0&&pix_x<=c1x1) ||
                          (pix_x>=c2x0&&pix_x<=c2x1) || (pix_x>=c3x0&&pix_x<=c3x1) ||
                          (pix_x>=c4x0&&pix_x<=c4x1) || (pix_x>=c5x0&&pix_x<=c5x1) ||
                          (pix_x>=c6x0&&pix_x<=c6x1));
                #10;
            end
        end
        pix_valid=0;

        // Frame 1 readout starts
        frame_end=1; #10; frame_end=0;
        $display("  Frame1 readout started");

        // =====================================================
        // Main clock loop: handle Frame 1 partial readout,
        // inject Frame 2 during readout, verify Frame 2 completes
        // =====================================================
        repeat(800000) @(posedge clk) begin
            // --- norm_valid pulse detection ---
            if (norm_valid && norm_valid_d1) begin
                $display("FAIL: norm_valid is not a one-cycle pulse");
                $finish;
            end

            if (norm_valid && !norm_valid_d1) begin
                $display("  norm_valid: char=%0d (time=%0t)", norm_char_idx, $time);
                if (frame1_done) seen[norm_char_idx] = 1;

                // After first 2 chars of Frame 1, schedule Frame 2 injection
                if (!frame2_inject && !frame1_done && norm_char_idx >= 1) begin
                    frame2_inject = 1;
                end
            end

            norm_valid_d1 = norm_valid;
            if (norm_ack && !norm_ack_d1) $display("  >>> norm_ack FIRED (time=%0t)", $time);
            norm_ack_d1 = norm_ack;

            // --- Inject Frame 2: frame_start during Frame 1 readout ---
            if (frame2_inject && !frame1_done && !norm_valid) begin
                $display("=== Frame 2 injected (abort Frame 1 readout) ===");
                frame1_done = 1;
                frame_start = 1; #10; frame_start = 0;
                seen = 0;

                // Normalizer clears RAM (512 cycles)
                repeat(600) @(posedge clk);

                // Re-trigger char_segmenter for Frame 2
                @(negedge clk);
                frame_end = 1; @(posedge clk); @(posedge clk); frame_end = 0;
                repeat(30) @(posedge clk);
                $display("  Frame2 char boxes: c0:%0d-%0d c6:%0d-%0d y:%0d-%0d",
                    c0x0,c0x1,c6x0,c6x1,cy0,cy1);

                // Drive Frame 2 pixels
                for (py=0; py<300; py=py+1) begin
                    for (pix_x=0; pix_x<500; pix_x=pix_x+1) begin
                        pix_valid=1; pix_y=py;
                        binary = (py>=cy0 && py<=cy1) &&
                                 ((pix_x>=c0x0&&pix_x<=c0x1) || (pix_x>=c1x0&&pix_x<=c1x1) ||
                                  (pix_x>=c2x0&&pix_x<=c2x1) || (pix_x>=c3x0&&pix_x<=c3x1) ||
                                  (pix_x>=c4x0&&pix_x<=c4x1) || (pix_x>=c5x0&&pix_x<=c5x1) ||
                                  (pix_x>=c6x0&&pix_x<=c6x1));
                        #10;
                    end
                end
                pix_valid=0;

                // Frame 2 readout
                frame_end = 1; #10; frame_end = 0;
                $display("  Frame2 readout started");
            end

            // --- result_valid detection ---
            if (result_valid) begin
                rv_latch <= 1;
                $display("  >>> result_valid FIRED: ascii6=%h", result_ascii6);
            end

            // --- Frame 2 completion ---
            if (frame1_done && seen == 7'b1111111 && !norm_valid && !frame2_done) begin
                frame2_done = 1;
                $display("  Frame2 all 7 chars seen, waiting for result_valid...");
            end
            // Check result_valid after Frame 2 complete (gives matcher time)
            if (frame2_done && rv_latch) begin
                $display("  Frame2 result_valid fired, ascii6=%h", result_ascii6);
                $display("PASS tb_lpr_frame_pipeline");
                $finish;
            end
        end
        $display("FAIL: timeout (seen=%b frame1=%0d frame2=%0d rv=%0d)",
            seen, frame1_done, frame2_done, rv_latch);
        $finish;
    end
endmodule
