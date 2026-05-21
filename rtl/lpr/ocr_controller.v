module ocr_controller (
    input  wire clk,
    input  wire rst_n,
    // Char normalizer sequential output
    input  wire        norm_valid,
    input  wire [2:0]  norm_char_idx,
    input  wire [511:0] norm_bits,
    // Result
    output reg         result_valid,
    output reg  [47:0] result_ascii6
);
    // FSM: IDLE → collect 7 chars → MATCH_CHAR_1..6 → DONE
    localparam ST_IDLE    = 3'd0;
    localparam ST_COLLECT = 3'd1;  // wait for all 7 norm_bits
    localparam ST_MATCH   = 3'd2;  // trigger matcher, wait for done
    localparam ST_NEXT    = 3'd3;  // move to next char or finish
    localparam ST_DONE    = 3'd4;

    reg [2:0] state;
    reg [2:0] char_idx;

    // norm_bits storage (captured one char at a time)
    reg [511:0] stored_bits [0:6];
    reg [2:0]   collected_cnt;  // how many chars collected

    // template_matcher interface
    reg         matcher_start;
    wire        matcher_busy, matcher_done;
    wire [7:0]  matcher_best_ascii;
    wire [15:0] matcher_best_distance;
    wire [15:0] matcher_confidence;
    reg [511:0] matcher_char_bits;
    reg [2:0]   matcher_kind_mask;

    reg [7:0] ascii_reg [1:6];  // chars 1-6 (skip char 0 = province)

    template_matcher u_matcher (
        .clk(clk),.rst_n(rst_n),.start(matcher_start),
        .char_bits(matcher_char_bits),.allowed_kind_mask(matcher_kind_mask),
        .busy(matcher_busy),.done(matcher_done),
        .best_ascii(matcher_best_ascii),.best_distance(matcher_best_distance),
        .confidence(matcher_confidence)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            char_idx <= 0; collected_cnt <= 0;
            matcher_start <= 0; matcher_char_bits <= 512'd0;
            matcher_kind_mask <= 3'b000;
            result_valid <= 1'b0; result_ascii6 <= 48'd0;
            ascii_reg[1]<=8'd0;ascii_reg[2]<=8'd0;ascii_reg[3]<=8'd0;
            ascii_reg[4]<=8'd0;ascii_reg[5]<=8'd0;ascii_reg[6]<=8'd0;
            stored_bits[0]<=512'd0;stored_bits[1]<=512'd0;stored_bits[2]<=512'd0;
            stored_bits[3]<=512'd0;stored_bits[4]<=512'd0;stored_bits[5]<=512'd0;
            stored_bits[6]<=512'd0;
        end else begin
            matcher_start <= 1'b0;
            result_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    collected_cnt <= 0;
                    if (norm_valid && norm_char_idx == 0) begin
                        stored_bits[0] <= norm_bits;
                        collected_cnt <= 1;
                        state <= ST_COLLECT;
                    end
                end

                ST_COLLECT: begin
                    if (norm_valid) begin
                        stored_bits[norm_char_idx] <= norm_bits;
                        collected_cnt <= collected_cnt + 1;
                        if (norm_char_idx == 6) begin
                            char_idx <= 1;  // skip province (char 0)
                            state <= ST_MATCH;
                        end
                    end
                end

                ST_MATCH: begin
                    // char 1: letter only; chars 2-6: digit+letter
                    matcher_kind_mask <= (char_idx == 3'd1) ? 3'b010 : 3'b011;
                    matcher_char_bits <= stored_bits[char_idx];
                    matcher_start <= 1'b1;
                    state <= ST_NEXT;
                end

                ST_NEXT: begin
                    // Wait for matcher_done (matcher is busy after start)
                    if (matcher_done) begin
                        ascii_reg[char_idx] <= matcher_best_ascii;
                        if (char_idx == 6) begin
                            state <= ST_DONE;
                        end else begin
                            char_idx <= char_idx + 1;
                            state <= ST_MATCH;
                        end
                    end
                end

                ST_DONE: begin
                    result_ascii6 <= {ascii_reg[1],ascii_reg[2],ascii_reg[3],
                                      ascii_reg[4],ascii_reg[5],ascii_reg[6]};
                    result_valid <= 1'b1;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
