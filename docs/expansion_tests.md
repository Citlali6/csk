# Expansion A+C Test Log

## Expansion A: Distance Variation

Changes made:
- `projection_locator`: configurable search window via `plate_pixel_classifier` search_x0/y0/x1/y1 ports
- `roi_tracker`: EMA smoothing `(roi_prev*3 + plate_current)/4` for stable tracking when plate moves

### Test Cases

- Near plate result: PENDING (board test required)
- Mid plate result: PENDING (board test required)
- Far plate result: PENDING (board test required)

## Expansion C: Lighting Variation

Changes made:
- `roi_binarizer`: added `threshold_mode` input (0=fixed, 1=roi_mean)
- ROI mean accumulation: to be implemented in top-level FSM that computes ROI pixel sum during each frame and feeds `roi_mean_threshold` back to binarizer

### Test Cases

- Normal light result: PENDING (board test required)
- Darker light result: PENDING (board test required)
- Brighter light result: PENDING (board test required)

## Final Notes

- Search window mode: configurable via plate_pixel_classifier parameters
- Threshold mode: selectable via top-level parameter (default fixed)
- Remaining weaknesses: full auto-threshold (ROI mean) requires frame-level accumulator FSM not yet wired at top level
