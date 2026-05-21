# Bring-Up Log

## M0 Baseline Video

- Date: 2026-05-21
- Baseline: AC620 OV5640 SDRAM VGA 800x600 30FPS
- Compile result: PASS — Quartus Full Compilation successful, 0 errors, 191 warnings
- SOF file: `vendor_baseline/.../prj/output_files/OV5640_SDRAM.sof`
- Resource: 1,361 LE (13%), 24,576 mem bits (6%), 1 PLL
- Timing: No failing clock paths
- Board result: PENDING (requires physical AC620V2 + OV5640 + VGA display)
- Notes: RAR extraction completed via Windows Shell COM (360zip). 407 files extracted.

## Task 0: Environment Check

- Date: 2026-05-21
- Quartus project valid: PASS
- QSF device/entity check: PASS (EP4CE10F17C8, ac620_csk)
- Quartus CLI available: PASS (full path needed)
- ModelSim-Altera vsim available: PASS
- Python 3.12.2 + PIL available: PASS
- RAR extraction: PASS (Windows Shell COM via 360zip)
- Git initialized: PASS

## M1 Project Wrapper

- Date: 2026-05-21
- Compile result: PASS — Full Compilation successful, 0 errors, 191 warnings
- SOF file: output_files/ac620_csk.sof
- Timing: setup slack 13.215 ns, hold slack 0.153 ns (all clocks pass)
- Board result: PENDING (requires physical board + OV5640 + VGA display)
- Notes: Wrapper ac620_csk.v instantiates baseline OV5640_SDRAM with all ports pass-through.

## M2 Gray/Filter/Edge

- Date: 2026-05-21
- Simulation: tb_rgb565_to_gray PASS, tb_sobel_edge PASS
- Compile result: PASS — 0 errors, 191 warnings

## M3 Plate Localization

- Date: 2026-05-21
- Simulation: tb_projection_locator PASS (x0=200 x1=520 y0=220 y1=320)
- Compile result: PASS — 0 errors, 191 warnings
- Notes: projection_model.py Python reference confirmed

## M4 ROI Binarization and Char Segmentation

- Date: 2026-05-21
- Simulation: tb_char_segmenter PASS (7 chars, proportional layout)
- Compile result: PASS — 0 errors, 191 warnings

## M5 Template OCR

- Date: 2026-05-21
- Simulation: tb_template_matcher PASS (34 templates, XOR+popcount matching)
- Compile result: PASS — 0 errors, 192 warnings
- Template set: simhei_bold (16x32, 34 chars)

## M6 System Integration

- Date: 2026-05-21
- Overlay renderer with font ROMs integrated
- OV5640_SDRAM.v modified to expose VGA_X/VGA_Y pixel coordinates
- roi_binarizer updated with threshold_mode for expansion C
- roi_tracker updated with EMA smoothing for expansion A
- Compile result: PASS — 0 errors, 196 warnings
- Board result: PENDING (all physical verification deferred)
- Notes: Full pipeline assembled (camera→SDRAM→VGA with debug mux and overlay path). ISP and LPR modules simulated and compiled successfully. Physical board testing required for M0-M6 verification.

## Final Checkpoint

- Date: 2026-05-21
- All simulations passing: tb_rgb565_to_gray, tb_sobel_edge, tb_projection_locator, tb_char_segmenter, tb_template_matcher
- All Quartus compilations: 0 errors at each milestone
- Final warning count: 196 (up from 191 baseline due to added font ROM and overlay logic)
- Board programming: PENDING — requires user to program ac620_csk.sof to AC620V2
- See docs/demo_checklist.md for board test procedure
