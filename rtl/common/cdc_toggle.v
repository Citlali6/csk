// Toggle synchronizer: pulse flag from src_clk domain to dst_clk domain.
// Src: toggle a flag when new data is latched
// Dst: detect toggle change → latch data
module cdc_toggle #(parameter DW = 11) (
    input  wire             src_clk,
    input  wire             src_rst_n,
    input  wire             src_valid,       // pulse: new data ready in src domain
    input  wire [DW-1:0]    src_data,

    input  wire             dst_clk,
    input  wire             dst_rst_n,
    output reg              dst_valid,       // pulse: data valid in dst domain
    output reg  [DW-1:0]    dst_data
);
    // Source domain: toggle flag on valid
    reg src_toggle;
    reg [DW-1:0] src_shadow;

    always @(posedge src_clk or negedge src_rst_n) begin
        if (!src_rst_n) begin
            src_toggle <= 1'b0;
            src_shadow <= 0;
        end else if (src_valid) begin
            src_toggle <= ~src_toggle;
            src_shadow <= src_data;
        end
    end

    // Destination domain: 2-FF sync + edge detect
    reg [1:0] dst_toggle_sync;
    reg       dst_toggle_prev;
    reg [DW-1:0] dst_shadow;

    always @(posedge dst_clk or negedge dst_rst_n) begin
        if (!dst_rst_n) begin
            dst_toggle_sync <= 2'b00;
            dst_toggle_prev <= 1'b0;
            dst_shadow <= 0;
            dst_valid <= 1'b0;
            dst_data <= 0;
        end else begin
            dst_toggle_sync <= {dst_toggle_sync[0], src_toggle};
            dst_toggle_prev <= dst_toggle_sync[1];

            dst_valid <= 1'b0;
            // Rising or falling edge on synchronized toggle
            if (dst_toggle_sync[1] != dst_toggle_prev) begin
                dst_data <= src_shadow;
                dst_valid <= 1'b1;
            end
        end
    end
endmodule
