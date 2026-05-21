from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

CHARS = "0123456789ABCDEFGHJKLMNPQRSTUVWXYZ"
DIGITS = set("0123456789")
LETTERS = set("ABCDEFGHJKLMNPQRSTUVWXYZ")
W = 16
H = 32

TEMPLATE_SETS = [
    {
        "name": "simhei_bold",
        "fonts": [r"C:\Windows\Fonts\simhei.ttf"],
        "size": 27,
        "stroke": 1,
    },
    {
        "name": "msyh_bold",
        "fonts": [r"C:\Windows\Fonts\msyhbd.ttc", r"C:\Windows\Fonts\msyh.ttc"],
        "size": 27,
        "stroke": 1,
    },
    {
        "name": "simhei_heavy",
        "fonts": [r"C:\Windows\Fonts\simhei.ttf"],
        "size": 28,
        "stroke": 2,
    },
]

def load_font(fonts, size):
    for candidate in fonts:
        path = Path(candidate)
        if path.exists():
            return ImageFont.truetype(str(path), size=size)
    raise FileNotFoundError(f"No usable font found in {fonts}")

def template_kind(ch):
    if ch in DIGITS:
        return 0b001
    if ch in LETTERS:
        return 0b010
    return 0

def glyph_bits(ch, cfg):
    font = load_font(cfg["fonts"], cfg["size"])
    img = Image.new("L", (W, H), 0)
    draw = ImageDraw.Draw(img)
    bbox = draw.textbbox((0, 0), ch, font=font)
    text_w = bbox[2] - bbox[0]
    text_h = bbox[3] - bbox[1]
    x = max(0, (W - text_w) // 2 - bbox[0])
    y = max(0, (H - text_h) // 2 - bbox[1])
    draw.text((x, y), ch, fill=255, font=font, stroke_width=cfg["stroke"], stroke_fill=255)
    return "".join("1" if img.getpixel((x, y)) >= 96 else "0" for y in range(H) for x in range(W))

def write_mem(entries, name):
    with Path(f"templates_16x32_{name}.mem").open("w", encoding="ascii") as f:
        for ch, bits, kind in entries:
            f.write(f"{int(bits, 2):0128x} {kind:01x} // {ch}\n")

def write_verilog(entries, name):
    out = Path(rf"..\rtl\lpr\template_rom_{name}.v")
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open("w", encoding="ascii") as f:
        module_name = f"template_rom_{name}"
        f.write(f"module {module_name} (\n")
        f.write("    input  wire [5:0] template_index,\n")
        f.write("    output reg  [511:0] template_bits,\n")
        f.write("    output reg  [7:0] template_ascii,\n")
        f.write("    output reg  [2:0] template_kind\n")
        f.write(");\n")
        f.write("    always @(*) begin\n")
        f.write("        case (template_index)\n")
        for idx, (ch, bits, kind) in enumerate(entries):
            f.write(f"            6'd{idx}: begin template_ascii = 8'h{ord(ch):02x}; template_kind = 3'b{kind:03b}; template_bits = 512'h{int(bits, 2):0128x}; end\n")
        f.write("            default: begin template_ascii = 8'h3f; template_kind = 3'b000; template_bits = 512'h0; end\n")
        f.write("        endcase\n")
        f.write("    end\n")
        f.write("endmodule\n")

def main():
    for cfg in TEMPLATE_SETS:
        entries = [(ch, glyph_bits(ch, cfg), template_kind(ch)) for ch in CHARS]
        write_mem(entries, cfg["name"])
        write_verilog(entries, cfg["name"])
        print(f"wrote template set {cfg['name']}")
    print("After board testing, copy the best template_rom_<set>.v to rtl\\lpr\\template_rom.v or instantiate that set explicitly.")

if __name__ == "__main__":
    main()
