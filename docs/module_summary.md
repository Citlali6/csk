# Module Summary

## Camera

OV5640 is configured through SCCB/IIC and outputs RGB565 DVP video at 800x600@30fps. The initialization table (`I2C_OV5640_RGB565_Config.v`) programs 254 registers.

- `I2C_Controller.v` — SCCB/IIC bus controller
- `I2C_OV5640_Init_RGB565.v` — OV5640 initialization state machine
- `I2C_OV5640_RGB565_Config.v` — Register LUT (254 entries)
- `CMOS_Capture_RGB565.v` — DVP pixel capture to RGB565

## Memory

SDRAM buffers captured frames for display. The 4-port SDRAM controller handles write (from camera) and read (to VGA) concurrently.

- `Sdram_Control_4Port.v` — 100MHz controller with 2 write + 2 read FIFO ports
- `Sdram_WR_FIFO.v` / `Sdram_RD_FIFO.v` — Clock-domain-crossing FIFOs
- `command.v`, `control_interface.v`, `sdr_data_path.v` — Low-level SDRAM protocol

## ISP (Image Signal Processing)

- `rgb565_to_gray.v` — RGB565 to 8-bit grayscale (approximation formula)
- `line_buffer_3x3.v` — Two-line buffer forming 3x3 pixel window
- `sobel_edge.v` — Sobel edge detection with configurable threshold

## License Plate Location

- `plate_pixel_classifier.v` — Blue mask + edge candidate pixel classification
- `projection_locator.v` — Row/column projection with FSM-based span detection
- `roi_tracker.v` — Multi-frame stability with EMA smoothing

## Character Processing

- `roi_binarizer.v` — Fixed or adaptive threshold binarization within ROI
- `char_segmenter.v` — Proportional 7-character layout based on ROI width
- `char_normalizer.v` — Nearest-neighbor 16x32 grid downsampling
- `template_rom.v` — 16x32 character templates (SimHei bold, 34 chars)
- `template_matcher.v` — Serial XOR+popcount matching with kind filtering
- `result_stabilizer.v` — Consecutive-frame result confirmation

## Display

- `VGA_Ctrl.v` — VGA timing generation (800x600)
- `debug_video_mux.v` — 6 display modes (original, gray, edge, binary, candidate, overlay)
- `overlay_renderer.v` — ROI box, char boxes, and recognition text overlay
- `font_rom_ascii.v` — 8x16 ASCII font ROM (0-9, A-Z)
- `font_rom_cn_yu.v` — 16x16 Chinese character font for "渝"

## Tooling

- `bmp_to_mem.py` — BMP/PNG to RGB565 hex conversion
- `make_templates.py` — 16x32 OCR template generation (3 font sets)
- `make_fonts.py` — Display font ROM generation
- `projection_model.py` — Python reference model for projection locator
- `video_stream_driver.vh` — Reusable pixel-driving task for testbenches
