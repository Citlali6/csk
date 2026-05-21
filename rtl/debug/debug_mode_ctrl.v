module debug_mode_ctrl (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       key_next_n,
    output reg  [2:0] debug_mode
);
    reg key_d0;
    reg key_d1;
    wire key_fall;

    assign key_fall = key_d1 & ~key_d0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            key_d0 <= 1'b1;
            key_d1 <= 1'b1;
        end else begin
            key_d0 <= key_next_n;
            key_d1 <= key_d0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            debug_mode <= 3'd0;
        end else if (key_fall) begin
            if (debug_mode == 3'd5)
                debug_mode <= 3'd0;
            else
                debug_mode <= debug_mode + 3'd1;
        end
    end
endmodule
