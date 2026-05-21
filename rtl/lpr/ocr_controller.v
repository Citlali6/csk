module ocr_controller (
    input  wire clk,
    input  wire rst_n,
    input  wire norm_valid,
    input  wire [511:0] norm_bits_0, input wire [511:0] norm_bits_1,
    input  wire [511:0] norm_bits_2, input wire [511:0] norm_bits_3,
    input  wire [511:0] norm_bits_4, input wire [511:0] norm_bits_5,
    input  wire [511:0] norm_bits_6,
    output reg  result_valid,
    output reg  [47:0] result_ascii6
);
    // FSM: IDLE → MATCH_0 → MATCH_1 → ... → MATCH_6 → DONE
    localparam ST_IDLE   = 3'd0;
    localparam ST_MATCH  = 3'd1;
    localparam ST_WAIT   = 3'd2;
    localparam ST_DONE   = 3'd3;

    reg [2:0] state;
    reg [2:0] char_idx;

    // template_matcher interface
    reg        matcher_start;
    wire       matcher_busy, matcher_done;
    wire [7:0] matcher_best_ascii;
    wire [15:0] matcher_best_distance;
    wire [15:0] matcher_confidence;
    reg [511:0] matcher_char_bits;
    reg [2:0]   matcher_kind_mask;

    reg [7:0]  ascii_reg [0:6];
    reg [3:0]  char_state; // 0=wait for start, 1=matching, 2=wait done

    wire [511:0] char_bits_mux;
    assign char_bits_mux = (char_idx == 3'd0) ? norm_bits_0 :
                           (char_idx == 3'd1) ? norm_bits_1 :
                           (char_idx == 3'd2) ? norm_bits_2 :
                           (char_idx == 3'd3) ? norm_bits_3 :
                           (char_idx == 3'd4) ? norm_bits_4 :
                           (char_idx == 3'd5) ? norm_bits_5 : norm_bits_6;

    template_matcher u_matcher (
        .clk(clk), .rst_n(rst_n),
        .start(matcher_start),
        .char_bits(matcher_char_bits),
        .allowed_kind_mask(matcher_kind_mask),
        .busy(matcher_busy), .done(matcher_done),
        .best_ascii(matcher_best_ascii),
        .best_distance(matcher_best_distance),
        .confidence(matcher_confidence)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            char_idx <= 0;
            matcher_start <= 0;
            matcher_char_bits <= 512'd0;
            matcher_kind_mask <= 3'b000;
            result_valid <= 1'b0;
            result_ascii6 <= 48'd0;
            char_state <= 0;
            ascii_reg[0] <= 8'd0; ascii_reg[1] <= 8'd0;
            ascii_reg[2] <= 8'd0; ascii_reg[3] <= 8'd0;
            ascii_reg[4] <= 8'd0; ascii_reg[5] <= 8'd0;
            ascii_reg[6] <= 8'd0;
        end else begin
            matcher_start <= 0;
            result_valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (norm_valid) begin
                        char_idx <= 0;
                        state <= ST_MATCH;
                        char_state <= 0;
                    end
                end

                ST_MATCH: begin
                    if (char_state == 0) begin
                        // char 0: fixed province 'YU' (渝) → ASCII 'Y'=8'h59
                        ascii_reg[0] <= 8'hD3;  // placeholder for 渝, displayed by overlay
                        // Set up matcher for current char
                        matcher_char_bits <= char_bits_mux;
                        // char 1: letter only, chars 2-6: digit+letter
                        matcher_kind_mask <= (char_idx == 3'd1 || char_idx == 3'd0) ? 3'b010 :
                                             ((char_idx >= 3'd2) ? 3'b011 : 3'b010);
                        if (char_idx == 3'd0) begin
                            // Skip province char (fixed 渝), go to char 1
                            char_idx <= 3'd1;
                        end else begin
                            matcher_start <= 1;
                            char_state <= 1;
                        end
                    end else if (char_state == 1 && matcher_busy) begin
                        char_state <= 2;
                    end
                end

                ST_WAIT: begin
                    if (matcher_done) begin
                        ascii_reg[char_idx] <= matcher_best_ascii;
                        if (char_idx == 3'd6) begin
                            state <= ST_DONE;
                        end else begin
                            char_idx <= char_idx + 1;
                            state <= ST_MATCH;
                            char_state <= 0;
                        end
                    end
                end

                ST_DONE: begin
                    result_ascii6 <= {ascii_reg[1], ascii_reg[2], ascii_reg[3],
                                     ascii_reg[4], ascii_reg[5], ascii_reg[6]};
                    result_valid <= 1'b1;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase

            // Transition from ST_MATCH to ST_WAIT when matcher starts
            if (state == ST_MATCH && char_state == 1 && !matcher_start)
                state <= ST_WAIT;
        end
    end
endmodule
