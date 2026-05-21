module template_matcher (
    input  wire clk,
    input  wire rst_n,
    input  wire start,
    input  wire [511:0] char_bits,
    input  wire [2:0] allowed_kind_mask,
    output reg  busy,
    output reg  done,
    output reg  [7:0] best_ascii,
    output reg  [15:0] best_distance,
    output reg  [15:0] confidence
);
    // Template ROM lookup
    reg  [5:0]  tmpl_idx;
    wire [511:0] tmpl_bits;
    wire [7:0]   tmpl_ascii;
    wire [2:0]   tmpl_kind;

    template_rom u_rom (
        .template_index(tmpl_idx),
        .template_bits(tmpl_bits),
        .template_ascii(tmpl_ascii),
        .template_kind(tmpl_kind)
    );

    // XOR and popcount for current template
    wire [511:0] xor_result;
    assign xor_result = char_bits ^ tmpl_bits;

    // Simple popcount: sum of 512 bits
    function [15:0] popcount;
        input [511:0] bits;
        integer j;
        begin
            popcount = 16'd0;
            for (j = 0; j < 512; j = j + 1)
                popcount = popcount + {15'd0, bits[j]};
        end
    endfunction

    wire [15:0] cur_dist;

    reg [15:0] best_dist_reg;
    reg [15:0] second_best_dist;
    reg [7:0]  best_char_reg;

    assign cur_dist = popcount(xor_result);

    localparam ST_IDLE   = 2'd0;
    localparam ST_MATCH  = 2'd1;
    localparam ST_DONE   = 2'd2;

    reg [1:0] state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            busy <= 1'b0;
            done <= 1'b0;
            best_ascii <= 8'h3f;  // '?'
            best_distance <= 16'hffff;
            confidence <= 16'd0;
            tmpl_idx <= 0;
            best_dist_reg <= 16'hffff;
            second_best_dist <= 16'hffff;
            best_char_reg <= 8'h3f;
        end else begin
            case (state)
                ST_IDLE: begin
                    done <= 1'b0;
                    if (start) begin
                        state <= ST_MATCH;
                        busy <= 1'b1;
                        tmpl_idx <= 0;
                        best_dist_reg <= 16'hffff;
                        second_best_dist <= 16'hffff;
                        best_char_reg <= 8'h3f;
                    end else begin
                        busy <= 1'b0;
                    end
                end

                ST_MATCH: begin
                    // Check if this template kind is allowed
                    if (tmpl_kind & allowed_kind_mask) begin
                        if (cur_dist < best_dist_reg) begin
                            second_best_dist <= best_dist_reg;
                            best_dist_reg <= cur_dist;
                            best_char_reg <= tmpl_ascii;
                        end else if (cur_dist < second_best_dist) begin
                            second_best_dist <= cur_dist;
                        end
                    end

                    if (tmpl_idx == 6'd33) begin  // 34 templates (0-33)
                        state <= ST_DONE;
                    end else begin
                        tmpl_idx <= tmpl_idx + 1;
                    end
                end

                ST_DONE: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                    best_ascii <= best_char_reg;
                    best_distance <= best_dist_reg;
                    confidence <= (second_best_dist > best_dist_reg) ?
                                  (second_best_dist - best_dist_reg) : 16'd0;
                    state <= ST_IDLE;
                end

                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
