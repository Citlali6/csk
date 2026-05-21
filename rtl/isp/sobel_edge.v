module sobel_edge (
    input  wire [7:0]  p00, input wire [7:0] p01, input wire [7:0] p02,
    input  wire [7:0]  p10, input wire [7:0] p11, input wire [7:0] p12,
    input  wire [7:0]  p20, input wire [7:0] p21, input wire [7:0] p22,
    input  wire [7:0]  threshold,
    output wire        edge_det,
    output wire [10:0] strength
);
    wire signed [10:0] gx;
    wire signed [10:0] gy;
    wire signed [10:0] sp00 = {3'b000, p00};
    wire signed [10:0] sp01 = {3'b000, p01};
    wire signed [10:0] sp02 = {3'b000, p02};
    wire signed [10:0] sp10 = {3'b000, p10};
    wire signed [10:0] sp12 = {3'b000, p12};
    wire signed [10:0] sp20 = {3'b000, p20};
    wire signed [10:0] sp21 = {3'b000, p21};
    wire signed [10:0] sp22 = {3'b000, p22};
    wire [10:0] abs_gx;
    wire [10:0] abs_gy;

    assign gx = -sp00 + sp02
              - (sp10 <<< 1) + (sp12 <<< 1)
              - sp20 + sp22;

    assign gy = -sp00 - (sp01 <<< 1) - sp02
              +  sp20 + (sp21 <<< 1) + sp22;

    assign abs_gx = gx[10] ? (~gx + 11'd1) : gx;
    assign abs_gy = gy[10] ? (~gy + 11'd1) : gy;
    assign strength = abs_gx + abs_gy;
    assign edge_det = strength > {3'b000, threshold};
endmodule
