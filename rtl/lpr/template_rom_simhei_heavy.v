module template_rom_simhei_heavy (
    input  wire [5:0] template_index,
    output reg  [511:0] template_bits,
    output reg  [7:0] template_ascii,
    output reg  [2:0] template_kind
);
    always @(*) begin
        case (template_index)
            6'd0: begin template_ascii = 8'h30; template_kind = 3'b001; template_bits = 512'h00000000000003800ff01ff83ffc7ffc7ffe7ffefe7efe7efe7ffc7ffc7ffc7ffc7ffc7ffe7efe7e7ffe7ffe7ffc3ffc1ff80ff003c000000000000000000000; end
            6'd1: begin template_ascii = 8'h31; template_kind = 3'b001; template_bits = 512'h000000000000000000c003e007e00fe01fe03fe07fe07fe07fe03fe03fe007e007e007e007e007e007e007e007e007e007e007e007e000000000000000000000; end
            6'd2: begin template_ascii = 8'h32; template_kind = 3'b001; template_bits = 512'h000000000000000003c00ff03ff87ffc7ffefffefffefc7efcfe38fe01fe01fc03fc07f80ff01fe03fe07ffc7ffefffefffefffe7ffe00000000000000000000; end
            6'd3: begin template_ascii = 8'h33; template_kind = 3'b001; template_bits = 512'h000000000000000001c00ff01ff83ffc7ffe7ffefffefe7e7cfe3ffe07fc0ffc07fe07fe39fefc7efc7efffefffe7ffe7ffc3ff80ff003c00000000000000000; end
            6'd4: begin template_ascii = 8'h34; template_kind = 3'b001; template_bits = 512'h0000000000000000003000fc00fc01fc03fc03fc07fc0ffc1ffc1ffc3ffc7ffc7ffcfffeffffffffffffffffffff01fc00fc00fc00fc00000000000000000000; end
            6'd5: begin template_ascii = 8'h35; template_kind = 3'b001; template_bits = 512'h000000000000000000001ffc3ffe3ffe3ffe7ffe7ffc7fe07ff8fffcfffcfffefffefc7e787ff87ffc7efffefffefffc7ffc3ff81ff007800000000000000000; end
            6'd6: begin template_ascii = 8'h36; template_kind = 3'b001; template_bits = 512'h000000000000000000e001f803f803f807f00ff00fe01fe03ff83ffc7ffe7ffffffffe7ffe3ffe3ffe3fff7fffff7ffe7ffe3ffc1ff803e00000000000000000; end
            6'd7: begin template_ascii = 8'h37; template_kind = 3'b001; template_bits = 512'h000000000000000000007ffeffffffffffffffff7ffe00fe01fc01fc03f803f807f007f007e00fe00fe00fc01fc01fc01fc01f801f8000000000000000000000; end
            6'd8: begin template_ascii = 8'h38; template_kind = 3'b001; template_bits = 512'h000000000000000003801ff03ff87ffc7ffefffefffefe7efffe7ffe7ffc7ffc7ffefffefffffc7ffc7ffffffffefffe7ffc3ffc1ff807c00000000000000000; end
            6'd9: begin template_ascii = 8'h39; template_kind = 3'b001; template_bits = 512'h000000000000000003801ff03ff87ffc7ffefffefffefc7efc7efcfefffefffefffc7ffc3ff81ff807f00ff00fe01fe01fc03f801f800f000000000000000000; end
            6'd10: begin template_ascii = 8'h41; template_kind = 3'b010; template_bits = 512'h0000000000000000018007e007e00fe00ff00ff01ff01ff81ff81ff83ff83ffc3ffc7ffc7ffe7ffe7ffefffffe7ffe7ffc7ffc3ffc3f700e0000000000000000; end
            6'd11: begin template_ascii = 8'h42; template_kind = 3'b010; template_bits = 512'h000000000000000000007ff0fff8fffcfffefffefffefe7efffefffefffefffcfffefffffffffe7ffe7ffffffffffffefffefffcfff03f800000000000000000; end
            6'd12: begin template_ascii = 8'h43; template_kind = 3'b010; template_bits = 512'h0000000000000000008007f01ffc3ffc3ffe7ffe7ffffe7ffe7ffe7ffe3ffe1cfe3efe7ffe7ffe7ffe7fffff7ffe7ffe3ffc1ffc0ff003c00000000000000000; end
            6'd13: begin template_ascii = 8'h44; template_kind = 3'b010; template_bits = 512'h000000000000000000007fe0fff0fff8fffcfffefffefefefe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffefefffefffefffcfff8fff0ffe03e000000000000000000; end
            6'd14: begin template_ascii = 8'h45; template_kind = 3'b010; template_bits = 512'h000000000000000000007ffefffefffefffefffefffcfe00fff0fffcfffefffefffefffcfff8fe00fe00fffeffffffffffffffff7ffe3ffc0000000000000000; end
            6'd15: begin template_ascii = 8'h46; template_kind = 3'b010; template_bits = 512'h000000000000000000007ffefffffffffffffffffffefe00fe00fff8fffcfffcfffcfffcfff8fe00fe00fe00fe00fe00fe00fe007e0038000000000000000000; end
            6'd16: begin template_ascii = 8'h47; template_kind = 3'b010; template_bits = 512'h000000000000000001800ff01ff83ffc3ffe7ffe7ffefe7efe7ffe7ffffefffefffffffffffffffffe7fffff7fff7fff3fff1fff0ffe03dc0000000000000000; end
            6'd17: begin template_ascii = 8'h48; template_kind = 3'b010; template_bits = 512'h000000000000000000007c7efe7ffe7ffe7ffe7ffe7ffe7ffffffffffffffffffffffffffffffe7ffe7ffe7ffe7ffe7ffe7ffe7ffc7e381c0000000000000000; end
            6'd18: begin template_ascii = 8'h4a; template_kind = 3'b010; template_bits = 512'h00000000000000000000007e007e007e007e007e007e007e007e007e007e007e7c7efe7efe7efe7efe7efffe7ffe7ffe3ffc3ff80ff003c00000000000000000; end
            6'd19: begin template_ascii = 8'h4b; template_kind = 3'b010; template_bits = 512'h000000000000000000007c7efe7ffefffffefffcfffcfff8fff0ffe0ffe0ffe0fff0fff0fff8fff8fffcfffefffefefffe7ffe7ffc3f381e0000000000000000; end
            6'd20: begin template_ascii = 8'h4c; template_kind = 3'b010; template_bits = 512'h000000000000000000007c00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fffeffffffffffffffff7ffe3ffc0000000000000000; end
            6'd21: begin template_ascii = 8'h4d; template_kind = 3'b010; template_bits = 512'h00000000000000000000fe7efeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff399c0000000000000000; end
            6'd22: begin template_ascii = 8'h4e; template_kind = 3'b010; template_bits = 512'h00000000000000000000fc7efe7ffe7fff7fff7ffffffffffffffffffffffffffffffffffffffffffffffffffffffefffefffefffc7e381c0000000000000000; end
            6'd23: begin template_ascii = 8'h50; template_kind = 3'b010; template_bits = 512'h000000000000000000007ff0fff8fffcfffefffffffffe7ffe7ffe7ffffffffefffefffcfff8fff0fe00fe00fe00fe00fe00fe007e0038000000000000000000; end
            6'd24: begin template_ascii = 8'h51; template_kind = 3'b010; template_bits = 512'h00000000000001800ff01ff83ffc7ffe7ffefffefe7ffe7ffe7ffe7ffe7ffefffffffffffffffffffffe7ffe7ffe3ffe3ffe0ffe03fc00380000000000000000; end
            6'd25: begin template_ascii = 8'h52; template_kind = 3'b010; template_bits = 512'h000000000000000000007ff0fff8fffcfffefffefffffe7ffe7ffffffffefffefffcfff8fff8fffcfffcfffefefefefffe7ffe7ffc3f381c0000000000000000; end
            6'd26: begin template_ascii = 8'h53; template_kind = 3'b010; template_bits = 512'h000000000000000001800ff01ff83ffc7ffc7ffefffefefefffe7ffc7ff83ffc1ffe3ffefffffefffe7ffffffffe7ffe7ffe3ffc1ff007c00000000000000000; end
            6'd27: begin template_ascii = 8'h54; template_kind = 3'b010; template_bits = 512'h000000000000000000007ffefffffffffffffffe7ffe0fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe00fe007e003800000000000000000; end
            6'd28: begin template_ascii = 8'h55; template_kind = 3'b010; template_bits = 512'h000000000000000000007c7efe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffe7ffffffffe7ffe7ffe3ffc1ff807c00000000000000000; end
            6'd29: begin template_ascii = 8'h56; template_kind = 3'b010; template_bits = 512'h00000000000000000000f83ffc3ffc7ffe7ffe7ffe7efefe7ffe7ffe7ffc3ffc3ffc3ff83ff81ff81ff81ff00ff00ff00fe00fe007e003c00000000000000000; end
            6'd30: begin template_ascii = 8'h57; template_kind = 3'b010; template_bits = 512'h00000000000000000000fffffffffffffffffffffffffffffffffffffffffffefffefffefffe7ffe7ffe7ffe7ffe7ffc7ffc7ffc3ffc1e780000000000000000; end
            6'd31: begin template_ascii = 8'h58; template_kind = 3'b010; template_bits = 512'h00000000000000000000fc7efe7ffeff7ffe7ffe3ffc3ff81ff81ff00ff00fe00ff01ff01ff83ff83ffc7ffc7ffefefefe7ffc7ffc3f701c0000000000000000; end
            6'd32: begin template_ascii = 8'h59; template_kind = 3'b010; template_bits = 512'h00000000000000000000fc3ffc3ffe7ffe7ffffe7ffe7ffc3ffc3ff81ff81ff00ff00fe00fe00fe00fe00fe00fe00fe00fe00fe007e003800000000000000000; end
            6'd33: begin template_ascii = 8'h5a; template_kind = 3'b010; template_bits = 512'h000000000000000000007ffe7ffe7ffe7ffe7ffe7ffe01fc03fc03f807f00ff00fe01fe03fc03f807f807ffefffffffffffffffffffe3ffc0000000000000000; end
            default: begin template_ascii = 8'h3f; template_kind = 3'b000; template_bits = 512'h0; end
        endcase
    end
endmodule
