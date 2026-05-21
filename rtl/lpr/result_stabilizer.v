module result_stabilizer (
    input  wire clk,
    input  wire rst_n,
    input  wire result_valid,
    input  wire [47:0] result_ascii6,
    output reg  stable_valid,
    output reg  [47:0] stable_ascii6
);
    reg [47:0] prev_result;
    reg [1:0] match_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            stable_valid <= 1'b0;
            stable_ascii6 <= 48'd0;
            prev_result <= 48'd0;
            match_cnt <= 0;
        end else begin
            if (result_valid) begin
                if (result_ascii6 == prev_result) begin
                    match_cnt <= match_cnt + 1;
                    if (match_cnt == 2) begin
                        stable_valid <= 1'b1;
                        stable_ascii6 <= result_ascii6;
                    end
                end else begin
                    match_cnt <= 0;
                end
                prev_result <= result_ascii6;
            end
        end
    end
endmodule
