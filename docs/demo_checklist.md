# Demo Checklist

- [ ] AC620V2 powered by DC supply when display peripherals are connected.
- [ ] OV5640 connected to CAMERA port.
- [ ] VGA cable connected to display.
- [ ] Baseline live video visible.
- [ ] Debug mode 0 shows original image (default mode).
- [ ] Debug mode 1 shows grayscale image.
- [ ] Debug mode 2 shows edge image.
- [ ] Debug mode 3 shows binary ROI image.
- [ ] Debug mode 4 shows candidate pixels.
- [ ] Debug mode 5 shows overlay with ROI, char boxes, and result.
- [ ] Fixed plate 1 recognized.
- [ ] Fixed plate 2 recognized.
- [ ] Fixed plate 3 recognized.
- [ ] Distance variation demo prepared.
- [ ] Lighting variation demo prepared.

## Demo Setup

1. Power on AC620V2 board
2. Connect OV5640 camera module
3. Connect VGA display
4. Program `output_files/ac620_csk.sof` via Quartus Programmer
5. Place printed license plate in camera view
6. Cycle debug modes via key input (mode 5 = overlay)
