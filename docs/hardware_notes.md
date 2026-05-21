# Hardware Notes

- Board: AC620V2, Cyclone IV E EP4CE10F17C8.
- Existing project root: `F:\fpga`.
- Existing Quartus project: `F:\fpga\ac620_csk.qpf`.
- Existing top-level entity: `ac620_csk`.
- Camera: OV5640 DVP module.
- Display bring-up path: VGA baseline first.
- Baseline archive: `10_套餐配套模块资料/摄像头/ACM5640-V5/Demos/ac620/AC620_OV5640V2_SDRAM_VGA800x600_30FPS.rar`.
- Baseline mode from vendor notes: RGB565, 800x600, 30FPS, Verilog OV5640 configuration, SDRAM frame buffer, VGA display.
- HDMI extension references: `09_扩展应用手册/AN603...` and `09_扩展应用手册/AN611...`.
- IIC/SCCB note: OV5640 initialization must be the only active SCCB/IIC master during camera setup. Do not enable EEPROM, RTC, or WM8731 IIC controllers at the same time.
- OV5640 init source file found in extracted baseline: `prj/rtl/sccb/I2C_OV5640_Init_RGB565.v`
- OV5640 config table: `prj/rtl/sccb/I2C_OV5640_RGB565_Config.v`
- SDRAM controller source files found in extracted baseline:
  - Top: `prj/rtl/Sdram_Control_4Port/Sdram_Control_4Port.v`
  - Command: `prj/rtl/Sdram_Control_4Port/command.v`
  - Control interface: `prj/rtl/Sdram_Control_4Port/control_interface.v`
  - Data path: `prj/rtl/Sdram_Control_4Port/sdr_data_path.v`
  - Write FIFO: `prj/rtl/Sdram_Control_4Port/Sdram_WR_FIFO.v`
  - Read FIFO: `prj/rtl/Sdram_Control_4Port/Sdram_RD_FIFO.v`
- Baseline compilation (OV5640_SDRAM): 0 errors, 191 warnings — PASS
- Baseline resource usage:
  - Logic elements: 1,361 / 10,320 (13%)
  - Registers: 677
  - Memory bits: 24,576 / 423,936 (6%)
  - DSP multipliers: 0 / 46
  - PLLs: 1 / 2
- Board programming: PENDING — requires physical AC620V2 board with OV5640 connected

## Baseline Audit Result

- OV5640 init table source: `prj/rtl/sccb/I2C_OV5640_RGB565_Config.v`
- SDRAM controller top: `prj/rtl/Sdram_Control_4Port/Sdram_Control_4Port.v`
- FIFO interface summary: 4-port SDRAM controller with separate WR FIFO and RD FIFO
- Decision: keep vendor SDRAM/display path unchanged for first recognition-side integration.
