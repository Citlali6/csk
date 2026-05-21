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
    // Template ROM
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

    // Byte-sequential popcount (64 bytes of 512 bits)
    // Avoids massive 512-bit combinational XOR + popcount
    reg  [5:0]  byte_idx;    // 0..63
    reg  [15:0] accum_dist;
    reg  [7:0]  xor_byte;
    reg  [15:0] best_dist_reg;
    reg  [15:0] second_best_dist;
    reg  [7:0]  best_char_reg;

    // 8-bit popcount
    function [3:0] pop8;
        input [7:0] b;
        begin
            pop8 = b[0] + b[1] + b[2] + b[3] + b[4] + b[5] + b[6] + b[7];
        end
    endfunction

    localparam ST_IDLE      = 2'd0;
    localparam ST_BYTE_LOOP = 2'd1;
    localparam ST_EVAL      = 2'd2;
    localparam ST_DONE      = 2'd3;

    reg [1:0] state;

    wire [7:0] char_slice = char_bits[byte_idx*8 +: 8];
    wire [7:0] tmpl_slice = tmpl_bits[byte_idx*8 +: 8];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            busy <= 1'b0;
            done <= 1'b0;
            best_ascii <= 8'h3f;
            best_distance <= 16'hffff;
            confidence <= 16'd0;
            tmpl_idx <= 0;
            byte_idx <= 0;
            accum_dist <= 16'd0;
            best_dist_reg <= 16'hffff;
            second_best_dist <= 16'hffff;
            best_char_reg <= 8'h3f;
        end else begin
            done <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (start) begin
                        state <= ST_BYTE_LOOP;
                        busy <= 1'b1;
                        tmpl_idx <= 0;
                        byte_idx <= 0;
                        accum_dist <= 16'd0;
                        best_dist_reg <= 16'hffff;
                        second_best_dist <= 16'hffff;
                        best_char_reg <= 8'h3f;
                    end else begin
                        busy <= 1'b0;
                    end
                end

                ST_BYTE_LOOP: begin
                    accum_dist <= accum_dist + {12'd0, pop8(char_slice ^ tmpl_slice)};

                    if (byte_idx == 63) begin
                        // Full distance computed
                        state <= ST_EVAL;
                        byte_idx <= 0;
                    end else begin
                        byte_idx <= byte_idx + 1;
                    end
                end

                ST_EVAL: begin
                    if (tmpl_kind & allowed_kind_mask) begin
                        if (accum_dist < best_dist_reg) begin
                            second_best_dist <= best_dist_reg;
                            best_dist_reg <= accum_dist;
                            best_char_reg <= tmpl_ascii;
                        end else if (accum_dist < second_best_dist) begin
                            second_best_dist <= accum_dist;
                        end
                    end

                    if (tmpl_idx == 33) begin
                        state <= ST_DONE;
                    end else begin
                        tmpl_idx <= tmpl_idx + 1;
                        accum_dist <= 16'd0;
                        state <= ST_BYTE_LOOP;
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
