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
- Notes: Wrapper ac620_csk.v instantiates baseline OV5640_SDRAM with all ports pass-through. debug_mode_ctrl instantiated but not yet wired to display mux.
