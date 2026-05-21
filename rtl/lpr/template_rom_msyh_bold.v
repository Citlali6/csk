module template_rom_msyh_bold (
    input  wire [5:0] template_index,
    output reg  [511:0] template_bits,
    output reg  [7:0] template_ascii,
    output reg  [2:0] template_kind
);
    always @(*) begin
        case (template_index)
            6'd0: begin template_ascii = 8'h30; template_kind = 3'b001; template_bits = 512'h0000000000000000000000000000000007f00ffc1ffe3ffe7fff7f7ffe3ffe1ffc1ffc1ffc1ffc1ffc1ffc1ffc3ffe3f7f7f7fff3ffe3ffc1ff807f000000000; end
            6'd1: begin template_ascii = 8'h31; template_kind = 3'b001; template_bits = 512'h0000000000000000000000000000000001f003f00ff07ff07ff07ff07ff07ff07bf003f003f003f003f003f003f003f003f003f003f003f003f003f000000000; end
            6'd2: begin template_ascii = 8'h32; template_kind = 3'b001; template_bits = 512'h000000000000000000000000000000000fe03ff87ffc7ffc7ffe7ffe707e007e00fe00fe03fc07fc0ff81ff03fc07f80fffcfffefffefffefffefffe00000000; end
            6'd3: begin template_ascii = 8'h33; template_kind = 3'b001; template_bits = 512'h000000000000000000000000000000000fe03ff83ffc3ffe3ffe3cfe007e00fe1ffc1ffc1ff81ffe1ffe01ff003f703f7cff7fff7ffe7ffc7ff81fe000000000; end
            6'd4: begin template_ascii = 8'h34; template_kind = 3'b001; template_bits = 512'h00000000000000000000000000000000007e00fe00fe01fe03fe03fe07fe0ffe1ffe1ffe3f7e7e7efe7effffffffffffffffffff007e007e007e007e00000000; end
            6'd5: begin template_ascii = 8'h35; template_kind = 3'b001; template_bits = 512'h000000000000000000000000000000001ffe1ffe1ffe3ffe3ffe3ffc3f003ff03ffc3ffe3ffe3fff3dff003f003f103f3cff3ffe3ffe3ffc3ff80fe000000000; end
            6'd6: begin template_ascii = 8'h36; template_kind = 3'b001; template_bits = 512'h0000000000000000000000000000000001fe07ff0fff1fff3fff7fcf7f007ff8fffefffffffffffffe3ffc1ffc1ffe1f7f7f7fff3fff3ffe1ffc07f000000000; end
            6'd7: begin template_ascii = 8'h37; template_kind = 3'b001; template_bits = 512'h00000000000000000000000000000000ffffffffffffffffffff7fff007f00fe00fc01fc03f803f807f007f007f00fe00fe01fe01fc01fc01fc01fc000000000; end
            6'd8: begin template_ascii = 8'h38; template_kind = 3'b001; template_bits = 512'h0000000000000000000000000000000007f01ffc3ffe3ffe7fff7f7f7e3f7e3f7ffe3ffe1ffc3ffe7ffffffffc1ffc1ffe3fffff7fff7ffe1ffc07f000000000; end
            6'd9: begin template_ascii = 8'h39; template_kind = 3'b001; template_bits = 512'h0000000000000000000000000000000007e01ff83ffc7ffe7ffefefefc7ffc3ffc3ffe7fffff7fff7fff3fff0fff007e79fe7ffc7ffc7ff87ff03fc000000000; end
            6'd10: begin template_ascii = 8'h41; template_kind = 3'b010; template_bits = 512'h0000000000000000000000000000000001fc01fc03fe03fe07fe07ff07ff0fff0fff1fff1f9f1f9f3fff3fff7fff7fff7ffffe07fe07fc03fc03fc0300000000; end
            6'd11: begin template_ascii = 8'h42; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ff87ffe7fff7fff7fff7e7f7e1f7e3f7fff7fff7fff7fff7fff7e7f7e1f7e1f7e7f7fff7fff7fff7ffe7ff800000000; end
            6'd12: begin template_ascii = 8'h43; template_kind = 3'b010; template_bits = 512'h0000000000000000000000000000000000ff03ff0fff1fff3fff7fff7f807f00fe00fc00fc00fc00fc00fe00fe007f807fff3fff3fff1fff07ff01ff00000000; end
            6'd13: begin template_ascii = 8'h44; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ffc7fff7fff7fff7fff7fff7e0f7e077e077e037e037e037e037e077e077e0f7fff7fff7fff7fff7fff7ff800000000; end
            6'd14: begin template_ascii = 8'h45; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ffe7ffe7ffe7ffe7ffe7ffc7e007e007ffc7ffc7ffc7ffc7ffc7ff87e007e007ffc7ffe7ffe7ffe7ffe7ffe00000000; end
            6'd15: begin template_ascii = 8'h46; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ffe7ffe7ffe7ffe7ffe7ffc7f007f007f007ffc7ffc7ffc7ffc7ffc7ff87e007e007e007e007e007e007e0000000000; end
            6'd16: begin template_ascii = 8'h47; template_kind = 3'b010; template_bits = 512'h0000000000000000000000000000000000ff03ff0fff1fff3fff7fff7f807e00fe00fc7ffc7ffc7ffc7ffe7ffe3f7f837fff3fff3fff1fff07ff01ff00000000; end
            6'd17: begin template_ascii = 8'h48; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007e037e037e037e037e037e037e037e037fff7fff7fff7fff7fff7fff7e037e037e037e037e037e037e037e0300000000; end
            6'd18: begin template_ascii = 8'h4a; template_kind = 3'b010; template_bits = 512'h0000000000000000000000000000000003f003f003f003f003f003f003f003f003f003f003f003f003f003f003f0c7f0fff0ffe0ffe0ffc0ff807e0000000000; end
            6'd19: begin template_ascii = 8'h4b; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007e077e0f7e1f7e3f7e7f7e7f7eff7ffe7ffc7ff87ff87ff87ffc7ffe7fff7eff7e7f7e3f7e1f7e0f7e077e0700000000; end
            6'd20: begin template_ascii = 8'h4c; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007e007e007e007e007e007e007e007e007e007e007e007e007e007e007e007e007ffe7fff7fff7fff7fff7fff00000000; end
            6'd21: begin template_ascii = 8'h4d; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007f807f807fc07fc07fe07fe07fe07ff17ff17ff97ffb7ffb7fff7eff7eff7e7f7e7f7e7f7e3f7e3f7e1f7e1f00000000; end
            6'd22: begin template_ascii = 8'h4e; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007f007f807f807fc07fe07fe07ff07ff87ffc7ffc7efe7eff7e7f7e3f7e3f7e1f7e0f7e077e077e037e017e0100000000; end
            6'd23: begin template_ascii = 8'h50; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ff87ffe7fff7fff7fff7fff7f1f7f1f7f1f7f3f7fff7fff7fff7ffe7ff87e007e007e007e007e007e007e0000000000; end
            6'd24: begin template_ascii = 8'h51; template_kind = 3'b010; template_bits = 512'h0000000000000000000000000000000001fe07ff0fff1fff3fff7fff7f87ff03fe01fe01fe01fe01fe01fe01ff037f877fff3fff1fff0fff07ff01ff00030001; end
            6'd25: begin template_ascii = 8'h52; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007ffc7fff7fff7fff7fff7f7f7f1f7f1f7f3f7fff7fff7fff7ffe7ffe7eff7e7f7e3f7e3f7e1f7e0f7e0f7e0700000000; end
            6'd26: begin template_ascii = 8'h53; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000000ff81ffc7ffc7ffcfffcfffcfc00ff00ffc07ff07ff81ffc0ffe03fe00fee07efffefffefffcfffcfff03fc000000000; end
            6'd27: begin template_ascii = 8'h54; template_kind = 3'b010; template_bits = 512'h00000000000000000000000000000000ffffffffffffffffffffffff07f007f007f007f007f007f007f007f007f007f007f007f007f007f007f007f000000000; end
            6'd28: begin template_ascii = 8'h55; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007e037e037e037e037e037e037e037e037e037e037e037e037e037e037f037f077fff3fff3fff1fff0fff03fc00000000; end
            6'd29: begin template_ascii = 8'h56; template_kind = 3'b010; template_bits = 512'h00000000000000000000000000000000fc03fc07fc07fe07fe0ffe0f7f0f7f1f7f1f3f9f3f9f3fbf1fbf1fff0ffe0ffe0ffe07fc07fc07fc03f803f800000000; end
            6'd30: begin template_ascii = 8'h57; template_kind = 3'b010; template_bits = 512'h00000000000000000000000000000000fc1ffc1ffc1ffc3ffe3ffe3ffe3f7e7f7f7f7f7f3fff3fff3ffd3ffc1ffc1ffc1ff81ff80ff80ff00ff007f000000000; end
            6'd31: begin template_ascii = 8'h58; template_kind = 3'b010; template_bits = 512'h00000000000000000000000000000000fe07ff0f7f0f7f9f3f9f3fff1fff1fff0ffe07fe07fc07fc0ffe0ffe1fff3fff3fbf7f9fff1ffe0ffe0ffc0700000000; end
            6'd32: begin template_ascii = 8'h59; template_kind = 3'b010; template_bits = 512'h00000000000000000000000000000000fc0ffc0ffe1ffe1f7f1f7f3f3fbf3fff1ffe1ffe0ffc0ffc07f807f803f003f003f003f003f003f003f003f000000000; end
            6'd33: begin template_ascii = 8'h5a; template_kind = 3'b010; template_bits = 512'h000000000000000000000000000000007fff7fff7fff7fff7fff3fff007f00fe01fc03fc03f807f00ff00fe01fc03f807fff7fffffffffffffffffff00000000; end
            default: begin template_ascii = 8'h3f; template_kind = 3'b000; template_bits = 512'h0; end
        endcase
    end
endmodule
