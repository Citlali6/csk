module template_rom_simhei_bold (
    input  wire [5:0] template_index,
    output reg  [511:0] template_bits,
    output reg  [7:0] template_ascii,
    output reg  [2:0] template_kind
);
    always @(*) begin
        case (template_index)
            6'd0: begin template_ascii = 8'h30; template_kind = 3'b001; template_bits = 512'h0000000000000000000007c00fe01ff03ff83ef87c7c7c3c783c783c783c783c783c783c783c7c7c7c7c3ff83ff81ff00fe00380000000000000000000000000; end
            6'd1: begin template_ascii = 8'h31; template_kind = 3'b001; template_bits = 512'h0000000000000000000001c003c007c00fc01fc03fc03fc03bc013c003c003c003c003c003c003c003c003c003c003c003c00000000000000000000000000000; end
            6'd2: begin template_ascii = 8'h32; template_kind = 3'b001; template_bits = 512'h0000000000000000000007c01ff03ff83ff87e7c787c787c007c00f800f801f003f003e007c00f801f003ff87ffc7ffc7ffc0000000000000000000000000000; end
            6'd3: begin template_ascii = 8'h33; template_kind = 3'b001; template_bits = 512'h0000000000000000000007c00ff01ff83ff83e7c7c7c387c00f803f807f007f803f8007c107c783c7c7c7ffc3ff81ff00fe00380000000000000000000000000; end
            6'd4: begin template_ascii = 8'h34; template_kind = 3'b001; template_bits = 512'h00000000000000000000007000f800f801f803f803f807f80ff81ff81ff83ef87cf87ffcfffefffefffe00f800f800f800f00000000000000000000000000000; end
            6'd5: begin template_ascii = 8'h35; template_kind = 3'b001; template_bits = 512'h000000000000000000000ff01ff81ff83ff83ff03c003f803fe07ff07ff87cfc787c003c303c787cf87c7ff87ff83ff01fe00780000000000000000000000000; end
            6'd6: begin template_ascii = 8'h36; template_kind = 3'b001; template_bits = 512'h0000000000000000000000f001f003e003e007c00f800f801ff03ff83ffc3ffc7c3e7c3e783e783e7c3e7e7c3ffc1ff80ff003c0000000000000000000000000; end
            6'd7: begin template_ascii = 8'h37; template_kind = 3'b001; template_bits = 512'h000000000000000000003ffc7ffe7ffe7ffe3ffc007800f800f001f001e003e003c003c007c0078007800f800f800f000f000000000000000000000000000000; end
            6'd8: begin template_ascii = 8'h38; template_kind = 3'b001; template_bits = 512'h0000000000000000000007c01ff03ff83ff87c7c787c7c7c7cf83ff83ff03ff87ffc7c7c783c783c783c7ffc7ff83ff81ff007c0000000000000000000000000; end
            6'd9: begin template_ascii = 8'h39; template_kind = 3'b001; template_bits = 512'h0000000000000000000007c01ff03ff87ff87efc787cf87cf87c787c7cf87ff83ff81ff007f003e007c007c00f800f801f000e00000000000000000000000000; end
            6'd10: begin template_ascii = 8'h41; template_kind = 3'b010; template_bits = 512'h00000000000000000000038007c007c007e00fe00fe00fe00ff01ff01ff01ff83ff83ff83ff83ffc7c7c7c3c7c3ef83ef83e701c000000000000000000000000; end
            6'd11: begin template_ascii = 8'h42; template_kind = 3'b010; template_bits = 512'h000000000000000000003f807ff07ff87ff87ffc7c7c7c7c7c7c7ffc7ff87ff87ffc7c7c7c3e7c3e7c7c7ffc7ffc7ff87ff03f80000000000000000000000000; end
            6'd12: begin template_ascii = 8'h43; template_kind = 3'b010; template_bits = 512'h0000000000000000000003c00ff01ff81ffc3f7c3c3c7c3e7c3e7c3c7c007c007c1c7c3e7c3e7c3c7c7c3ffc3ffc1ff80ff003c0000000000000000000000000; end
            6'd13: begin template_ascii = 8'h44; template_kind = 3'b010; template_bits = 512'h000000000000000000003f007fe07ff07ff87ff87cfc7c7c7c7c7c3c7c3c7c3c7c3c7c3c7c7c7c7c7cfc7ff87ff87ff07fc03e00000000000000000000000000; end
            6'd14: begin template_ascii = 8'h45; template_kind = 3'b010; template_bits = 512'h000000000000000000003ff87ffc7ffc7ffc7ff87c007c007c007ff87ff87ff87ff87c007c007c007c007ffc7ffc7ffc7ffc3ff8000000000000000000000000; end
            6'd15: begin template_ascii = 8'h46; template_kind = 3'b010; template_bits = 512'h000000000000000000003ffc7ffc7ffc7ffc7ff87c007c007c007ff07ff07ff07ff07c007c007c007c007c007c007c007c003800000000000000000000000000; end
            6'd16: begin template_ascii = 8'h47; template_kind = 3'b010; template_bits = 512'h0000000000000000000003c00ff01ff83ff83efc3c7c7c3c7c3c7c3c7df87dfc7dfc7dfc7cfc7c3c7c7c3ffc3ffc1ffc0ffc039c000000000000000000000000; end
            6'd17: begin template_ascii = 8'h48; template_kind = 3'b010; template_bits = 512'h0000000000000000000038387c3c7c7c7c7c7c7c7c7c7c7c7c7c7ffc7ffc7ffc7ffc7c7c7c7c7c7c7c7c7c7c7c7c7c7c7c3c3838000000000000000000000000; end
            6'd18: begin template_ascii = 8'h4a; template_kind = 3'b010; template_bits = 512'h000000000000000000000038007c007c007c007c007c007c007c007c007c007c387c7c7c7c7c7c7c7c7c3ffc3ff81ff80ff003c0000000000000000000000000; end
            6'd19: begin template_ascii = 8'h4b; template_kind = 3'b010; template_bits = 512'h00000000000000000000383c7c7e7cfc7cf87df07ff07fe07fc07f807fc07fc07fe07fe07df07df07cf87cfc7c7c7c7e7c3e381c000000000000000000000000; end
            6'd20: begin template_ascii = 8'h4c; template_kind = 3'b010; template_bits = 512'h0000000000000000000038007c007c007c007c007c007c007c007c007c007c007c007c007c007c007c007ffc7ffc7ffc7ffc3ff8000000000000000000000000; end
            6'd21: begin template_ascii = 8'h4d; template_kind = 3'b010; template_bits = 512'h000000000000000000003c3c7c7c7e7c7e7c7efc7efc7efc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7ffc7bfc319c000000000000000000000000; end
            6'd22: begin template_ascii = 8'h4e; template_kind = 3'b010; template_bits = 512'h0000000000000000000038387c3c7c7c7e7c7e7c7f7c7f7c7ffc7ffc7ffc7ffc7ffc7ffc7dfc7dfc7dfc7cfc7cfc7c7c7c7c3838000000000000000000000000; end
            6'd23: begin template_ascii = 8'h50; template_kind = 3'b010; template_bits = 512'h000000000000000000003fc07ff07ff87ffc7ffc7c3c7c3e7c3e7c3c7ffc7ffc7ff87ff07f007c007c007c007c007c007c003800000000000000000000000000; end
            6'd24: begin template_ascii = 8'h51; template_kind = 3'b010; template_bits = 512'h0000000000000000000007c00ff01ff83ff87efc7c7c7c7c7c3c783c783e783e78fe79fc7dfc7dfc7dfc3ffc3ff81ffc0ffc03f8003000000000000000000000; end
            6'd25: begin template_ascii = 8'h52; template_kind = 3'b010; template_bits = 512'h000000000000000000003f807ff07ff87ffc7ffc7c7c7c3c7c7c7cfc7ffc7ff87ff07fe07df07df07cf87cf87c7c7c7c7c3e381c000000000000000000000000; end
            6'd26: begin template_ascii = 8'h53; template_kind = 3'b010; template_bits = 512'h0000000000000000000007c00ff01ff83ff87efc7c7c7c7c7e103fc01fe00ff807f800fc787c7c3c7c7c7efc3ffc3ff81ff007c0000000000000000000000000; end
            6'd27: begin template_ascii = 8'h54; template_kind = 3'b010; template_bits = 512'h000000000000000000003ff87ffc7ffc7ffc3ff807c007c007c007c007c007c007c007c007c007c007c007c007c007c007c00380000000000000000000000000; end
            6'd28: begin template_ascii = 8'h55; template_kind = 3'b010; template_bits = 512'h00000000000000000000383c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c3c7c7c7efc3ffc3ff81ff007c0000000000000000000000000; end
            6'd29: begin template_ascii = 8'h56; template_kind = 3'b010; template_bits = 512'h00000000000000000000701cf83ef83e783c7c7c7c7c3c7c3e783ef83ef81ef01ff01ff00ff00fe00fe00fe007c007c007c00380000000000000000000000000; end
            6'd30: begin template_ascii = 8'h57; template_kind = 3'b010; template_bits = 512'h00000000000000000000739cffdefffefffefffefffe7ffc7ffc7ffc7ffc7ffc7ffc7ffc3ffc3ff83ef83ef83ef83ef83ef81c70000000000000000000000000; end
            6'd31: begin template_ascii = 8'h58; template_kind = 3'b010; template_bits = 512'h0000000000000000000038387c7c7c7c3ef83ef81ff01ff00fe00fe007c007c00fe00fe01ff01ff03ef83ef87c7c7c7cf83e701c000000000000000000000000; end
            6'd32: begin template_ascii = 8'h59; template_kind = 3'b010; template_bits = 512'h00000000000000000000701cf83e7c3c7c7c3e783ef81ff01ff00fe00fe007c007c007c007c007c007c007c007c007c007c00380000000000000000000000000; end
            6'd33: begin template_ascii = 8'h5a; template_kind = 3'b010; template_bits = 512'h000000000000000000003ff87ffc7ffc3ffc1ffc00f801f001f003e003e007c00f800f801f003e003e007ffc7ffc7ffc7ffc3ff8000000000000000000000000; end
            default: begin template_ascii = 8'h3f; template_kind = 3'b000; template_bits = 512'h0; end
        endcase
    end
endmodule
