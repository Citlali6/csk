module ocr_controller (
    input  wire clk, rst_n,
    // char_normalizer streaming interface
    input  wire        norm_valid,     // pulse: char data ready
    input  wire [2:0]  norm_char_idx,
    input  wire [511:0] norm_bits,
    output reg         norm_ack,       // pulse: accepted, send next char
    // Result output
    output reg         result_valid,
    output reg  [47:0] result_ascii6
);
    // Streaming architecture per Codex P0-4:
    // - NO stored_bits[0:6] array (saves ~4255 registers)
    // - Each norm_valid → immediately trigger template_matcher
    // - matcher_done → store ascii, ack, wait for next char

    localparam ST_IDLE  = 3'd0;
    localparam ST_MATCH = 3'd1;
    localparam ST_WAIT  = 3'd2;
    localparam ST_DONE  = 3'd3;

    reg [2:0] state;
    reg [2:0] char_idx;

    // template_matcher
    reg         matcher_start;
    wire        matcher_busy, matcher_done;
    wire [7:0]  matcher_best_ascii;
    wire [15:0] matcher_best_distance, matcher_confidence;
    reg [511:0] matcher_char_bits;
    reg [2:0]   matcher_kind_mask;

    // Results: only 6 bytes for chars 1-6 (skip char 0 = province)
    reg [7:0] ascii_reg [1:6];

    template_matcher u_matcher (
        .clk(clk),.rst_n(rst_n),.start(matcher_start),
        .char_bits(matcher_char_bits),.allowed_kind_mask(matcher_kind_mask),
        .busy(matcher_busy),.done(matcher_done),
        .best_ascii(matcher_best_ascii),.best_distance(matcher_best_distance),
        .confidence(matcher_confidence)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state<=ST_IDLE; char_idx<=0;
            matcher_start<=0; matcher_char_bits<=512'd0; matcher_kind_mask<=3'b000;
            norm_ack<=0; result_valid<=0; result_ascii6<=48'd0;
            ascii_reg[1]<=0;ascii_reg[2]<=0;ascii_reg[3]<=0;
            ascii_reg[4]<=0;ascii_reg[5]<=0;ascii_reg[6]<=0;
        end else begin
            matcher_start <= 1'b0;
            norm_ack <= 1'b0;
            result_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (norm_valid) begin
                        // char 0 = province (渝), skip matching
                        if (norm_char_idx == 0) begin
                            norm_ack <= 1'b1; // skip immediately
                        end else begin
                            // Start matching for chars 1-6
                            matcher_char_bits <= norm_bits;
                            matcher_kind_mask <= (norm_char_idx == 3'd1) ? 3'b010 : 3'b011;
                            matcher_start <= 1'b1;
                            char_idx <= norm_char_idx;
                            state <= ST_MATCH;
                        end
                    end
                end

                ST_MATCH: begin
                    // matcher is busy, wait for done
                    if (matcher_done) begin
                        ascii_reg[char_idx] <= matcher_best_ascii;
                        norm_ack <= 1'b1; // ack, request next char
                        if (char_idx == 6) begin
                            state <= ST_DONE;
                        end else begin
                            state <= ST_IDLE; // wait for next norm_valid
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
