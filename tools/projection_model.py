def longest_span(counts, threshold):
    best = (0, -1, 0)
    start = None
    acc = 0
    for i, value in enumerate(counts):
        if value >= threshold:
            if start is None:
                start = i
                acc = 0
            acc += value
        elif start is not None:
            if i - 1 - start > best[1] - best[0]:
                best = (start, i - 1, acc)
            start = None
            acc = 0
    if start is not None and len(counts) - 1 - start > best[1] - best[0]:
        best = (start, len(counts) - 1, acc)
    return best

def locate(candidate_pixels, width=800, height=600, row_threshold=80, col_threshold=20):
    rows = [0] * height
    cols = [0] * width
    for x, y in candidate_pixels:
        rows[y] += 1
        cols[x] += 1
    y0, y1, row_score = longest_span(rows, row_threshold)
    x0, x1, col_score = longest_span(cols, col_threshold)
    w = x1 - x0 + 1
    h = y1 - y0 + 1
    valid = w >= 120 and h >= 30 and (h * 22 <= w * 10) and (w * 10 <= h * 50)
    return valid, x0, y0, x1, y1, row_score + col_score

def main():
    pixels = [(x, y) for y in range(220, 321) for x in range(200, 521)]
    result = locate(pixels)
    assert result[0], result
    assert result[1] <= 220 and result[3] >= 500, result
    assert result[2] <= 240 and result[4] >= 300, result
    print("PASS projection_model", result)

if __name__ == "__main__":
    main()
