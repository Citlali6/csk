from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

# Characters to include
CHARS = "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ?"

def find_font():
    candidates = [
        r"C:\Windows\Fonts\simhei.ttf",
        r"C:\Windows\Fonts\consola.ttf",
        r"C:\Windows\Fonts\cour.ttf",
    ]
    for c in candidates:
        if Path(c).exists():
            return c
    return None

def make_ascii_font(font_path):
    """Generate 8x16 ASCII font ROM Verilog"""
    font = ImageFont.truetype(font_path, size=13)
    lines = []
    lines.append("module font_rom_ascii (")
    lines.append("    input  wire [7:0] ascii,")
    lines.append("    input  wire [3:0] row,")
    lines.append("    output reg  [7:0] bits")
    lines.append(");")
    lines.append("    always @(*) begin")
    lines.append("        case ({ascii, row})")
    for ch in CHARS:
        img = Image.new("L", (8, 16), 0)
        draw = ImageDraw.Draw(img)
        bbox = draw.textbbox((0, 0), ch, font=font)
        tw = bbox[2] - bbox[0]
        th = bbox[3] - bbox[1]
        x = max(0, (8 - tw) // 2 - bbox[0])
        y = max(0, (16 - th) // 2 - bbox[1])
        draw.text((x, y), ch, fill=255, font=font)
        for row in range(16):
            byte_val = 0
            for col in range(8):
                if img.getpixel((col, row)) >= 128:
                    byte_val |= (1 << (7 - col))
            addr = (ord(ch) << 4) | row
            lines.append(f"            12'h{addr:03x}: bits = 8'h{byte_val:02x};")
    # Default: space (all zeros)
    lines.append("            default: bits = 8'h00;")
    lines.append("        endcase")
    lines.append("    end")
    lines.append("endmodule")
    out = Path("../rtl/overlay/font_rom_ascii.v")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines), encoding="ascii")
    print(f"wrote {out}")

def make_yu_font(font_path):
    """Generate 16x16 '渝' font ROM"""
    font = ImageFont.truetype(font_path, size=15)

    img = Image.new("L", (16, 16), 0)
    draw = ImageDraw.Draw(img)
    draw.text((-1, -1), "渝", fill=255, font=font)  # slight shift for centering

    lines = []
    lines.append("module font_rom_cn_yu (")
    lines.append("    input  wire [3:0] row,")
    lines.append("    output reg  [15:0] bits")
    lines.append(");")
    lines.append("    always @(*) begin")
    lines.append("        case (row)")
    for row in range(16):
        word = 0
        for col in range(16):
            if img.getpixel((col, row)) >= 128:
                word |= (1 << (15 - col))
        lines.append(f"            4'd{row}: bits = 16'h{word:04x};")
    lines.append("            default: bits = 16'h0000;")
    lines.append("        endcase")
    lines.append("    end")
    lines.append("endmodule")

    out = Path("../rtl/overlay/font_rom_cn_yu.v")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(lines), encoding="ascii")
    print(f"wrote {out}")

if __name__ == "__main__":
    fp = find_font()
    if fp:
        print(f"using font: {fp}")
        make_ascii_font(fp)
        make_yu_font(fp)
    else:
        print("no suitable font found")
