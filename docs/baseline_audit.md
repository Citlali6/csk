# Baseline Audit

## OV5640 Initialization Table

- Source file: `prj/rtl/sccb/I2C_OV5640_RGB565_Config.v`
- Module name: `I2C_OV5640_RGB565_Config`
- LUT size: 254 entries (plus 2 offset = 256 total addresses)
- Output mode: RGB565 (DVP)
- Output resolution: 800 x 600
- Target frame rate: 30 fps (0x3035 = 0x21)
- XCLK: 24 MHz (driven by FPGA from PLL clk_cmos)
- PCLK: 42 MHz (output from OV5640)
- Input clock to OV5640: 24 MHz
- `0x3035`: 0x21 — PLL multiplier (0x21=33 → 30fps)
- `0x3036`: 0x69 — PLL multiplier
- `0x3037`: 0x13 — PLL root divider [4], pre-divider [3:0] = 3
- `0x3808`: 0x03 — DVP output width [15:8] → width = 0x0320 = 800
- `0x3809`: 0x20 — DVP output width [7:0]
- `0x380A`: 0x02 — DVP output height [15:8] → height = 0x0258 = 600
- `0x380B`: 0x58 — DVP output height [7:0]
- `0x380C`: 0x07 — HTS [15:8] → HTS = 0x0764 = 1892
- `0x380D`: 0x64 — HTS [7:0]
- `0x380E`: 0x02 — VTS [15:8] → VTS = 0x02E4 = 740
- `0x380F`: 0xE4 — VTS [7:0]
- `0x4300`: 0x61 — Output format: RGB565 (bit[7:4]=6 → RGB565, bit[3:0]=1 → {R[4:0], G[5:3]}, {G[2:0], B[4:0]})
- `0x3820`: 0x47 — Flip (vertical mirror)
- `0x3821`: 0x01 — No horizontal mirror
- `0x3814`: 0x31 — Timing X increment (odd/even subsample control)
- `0x3815`: 0x31 — Timing Y increment

## SDRAM Controller

- SDRAM top module: `Sdram_Control_4Port`
- SDRAM low-level controller module: `command`, `control_interface`, `sdr_data_path`
- Write FIFO module: `Sdram_WR_FIFO`
- Read FIFO module: `Sdram_RD_FIFO`
- SDRAM data width (DSIZE): 16
- SDRAM address width (ASIZE): 24
- SDRAM clock: 100 MHz (from PLL c0: clk_sdr_ctrl)
- Write-side clock: cmos_pclk (~42 MHz)
- Read-side clock: CLK_VGA (VGA pixel clock, likely 40 MHz for 800x600)
- Write data width: 16-bit (RGB565)
- Read data width: 16-bit (RGB565)
- Write request signal: WR1 = cmos_frame_clken (pixel data valid from DVP capture)
- Read request signal: RD1 = VGA_Read (triggered by VGA_Ctrl to request pixel data for display)
- Write FIFO depth: 16-bit usedw; effective depth inferred from WR1_LENGTH = 256
- Read FIFO depth: 16-bit usedw; RD1_LENGTH = 256
- Burst length or transfer granularity: SC_BL = 1 (no burst; single-word transfers)
- Is SDRAM controller tightly coupled to VGA timing: **YES** — VGA_Ctrl drives RD1 read requests directly based on horizontal/vertical counters; SDRAM provides pixel data on demand
- If tightly coupled, first integration strategy: **keep vendor path unchanged** and tap recognition side-channel from DVP capture stream signals (cmos_frame_vsync, cmos_frame_href, cmos_frame_data, cmos_frame_clken)

## Key Baseline Signals for Recognition Side-Path

| Signal | Width | Source | Description |
|--------|-------|--------|-------------|
| `cmos_frame_vsync` | 1 | CMOS_Capture_RGB565 | Frame valid (active high per frame) |
| `cmos_frame_href` | 1 | CMOS_Capture_RGB565 | Line valid (active high per line) |
| `cmos_frame_data` | 16 | CMOS_Capture_RGB565 | RGB565 pixel data |
| `cmos_frame_clken` | 1 | CMOS_Capture_RGB565 | Pixel data valid strobe |
| `cmos_fps_rate` | 8 | CMOS_Capture_RGB565 | Frame rate indicator |

These signals are in the `cmos_pclk` clock domain. Recognition pipeline must either run in this domain or use proper CDC (clock domain crossing) to the system clock domain.

## PLL Configuration

From baseline top-level instantiation:
- `inclk0`: 50 MHz (board clock)
- `c0`: clk_sdr_ctrl (100 MHz for SDRAM controller)
- `c1`: sdram_clk (100 MHz, phase-shifted for SDRAM)
- `c2`: CLK_VGA (VGA pixel clock, typically 40 MHz for 800x600@60Hz)
- `c3`: clk_cmos (24 MHz for OV5640 XCLK)
