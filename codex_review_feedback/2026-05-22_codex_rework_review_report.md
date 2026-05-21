# GPT Codex Second Review Report for Claude Code

审查对象：`F:\fpga` 下的 AC620 OV5640 车牌识别工程，针对 Claude Code 第一轮返工后的状态。  
审查时间：2026-05-22  
审查方式：只读审查；未连接 AC620V2、OV5640、VGA 显示器；未运行新的综合或仿真命令。  
审查结论：**不通过。返工方向部分正确，但当前工程仍不能作为可上板识别版本交付。**

## 1. 复审摘要

Claude Code 的返工报告已经承认 P0-1/P0-3 仍未关闭，这是正确的。但报告中有几处结论需要修正：

1. `line_buffer_3x3` 已经被 Quartus 推断为 M9K，不是当前主要资源瓶颈。
2. 当前最大资源瓶颈是 `projection_locator`，综合后约 19,889 LE / 14,165 registers。
3. 当前顶层仍有跨时钟域错误，报告中声称的 2-FF CDC 同步器在代码里没有出现。
4. 当前 debug mux 仍未显示真实 edge/binary/candidate。
5. 当前 OCR 模块虽然有重写，但仍存在时序因果问题和控制 FSM 问题，且 QSF 中已被注释，未进入工程。
6. 当前 overlay 中文字符接入方向正确，但 ASCII 字符索引有偏移错误。
7. 当前 full compile 失败，STA 结果不能作为完整设计通过证据。
8. 当前工作树不是干净状态，不能说 P2-1 已完全关闭。

因此，本轮应保持结论为：**条件未通过，进入第二轮返工。**

## 2. 当前证据

### 2.1 Git 状态不是干净状态

只读检查结果显示：

```text
 M ac620_csk.qsf
 M rtl/isp/line_buffer_3x3.v
 M rtl/lpr/char_normalizer.v
 M rtl/lpr/projection_locator.v
 M rtl/lpr/template_matcher.v
 M rtl/overlay/overlay_renderer.v
 M rtl/top/ac620_csk.v
 M vendor_baseline/.../prj/OV5640_SDRAM.v
?? ac620_csk.sdc
?? claude_review_feedback/2026-05-22_claude_rework_feedback_to_codex.md
?? codex_review_feedback/2026-05-21_codex_approval_report.md
?? rtl/lpr/ocr_controller.v
?? rtl/top/pixel_counter.v
```

`924c137` 只提交了 Quartus partition 设置，返工代码本身尚未提交。当前阶段可以接受“正在返工中”，但不能宣称工作树干净或 P2-1 完全关闭。

### 2.2 当前 full compile 失败

`F:\fpga\output_files\ac620_csk.flow.rpt` 显示：

```text
Flow Status: Flow Failed
Total logic elements: 37,446 / 10,320 (363%)
Dedicated logic registers: 15,299 / 10,320 (148%)
Total memory bits: 37,376 / 423,936 (9%)
```

因此当前没有可用的完整设计 SOF 证据。

### 2.3 OCR 源文件被 QSF 注释

`F:\fpga\ac620_csk.qsf` 中：

```text
#set_global_assignment -name VERILOG_FILE rtl/lpr/template_rom.v
#set_global_assignment -name VERILOG_FILE rtl/lpr/template_matcher.v
#set_global_assignment -name VERILOG_FILE rtl/lpr/result_stabilizer.v
#set_global_assignment -name VERILOG_FILE rtl/lpr/char_normalizer.v
#set_global_assignment -name VERILOG_FILE rtl/lpr/ocr_controller.v
```

这说明当前工程不是 OCR 集成版本。

## 3. 阻塞问题

### P0-1：顶层仍未形成完整实时识别系统

证据：

- `F:\fpga\rtl\top\ac620_csk.v:73`
- `F:\fpga\rtl\top\ac620_csk.v:76`

当前 overlay 使用固定识别结果：

```verilog
.stable_ascii6(48'h594131323334),
.stable_valid(1'b0),
```

当前 debug mux 的 edge/binary/candidate 仍然是常量：

```verilog
.gray({sr[7:3],sr[7:2]}),
.edge_det(1'b0),
.binary(1'b0),
.candidate(1'b0),
```

影响：

- overlay 不是实际 OCR 输出。
- debug mode 的边缘、二值、候选点不可用于调试。
- 该版本仍不能演示“实时车牌号码识别”。

修改要求：

1. 不要用 stub 作为最终交付状态。
2. debug mux 至少应显示真实灰度、edge、candidate 或明确降级为 overlay-only。
3. 若要在 VGA 输出中显示 edge/binary/candidate，必须处理 DVP 处理流与 SDRAM/VGA 显示流之间的帧延迟和像素对齐问题。
4. 最小可接受方案：先保证 overlay 的 ROI 和字符框来自上一帧稳定结果，debug 模式只显示原图、灰度和 overlay；不要假装 edge/binary/candidate 已接入。

### P0-2：跨时钟域连接不正确

证据：

- `F:\fpga\rtl\top\ac620_csk.v:50-54`
- `F:\fpga\rtl\top\ac620_csk.v:67-74`

`projection_locator` 运行在 `cmos_pclk` 域：

```verilog
projection_locator u_pl (.clk(cmos_pclk), ...)
```

但 `roi_tracker` 使用 `clk`：

```verilog
roi_tracker u_rt (.clk(clk), .plate_valid(pv2), ...)
```

`pv2/px0/py0/px1/py1` 是 `cmos_pclk` 域信号，却直接进入 50MHz `clk` 域。随后 `rv/rx0/.../cv/c0a...` 又直接进入 `overlay_renderer`，而 overlay 运行在 `VGA_DCLK` 域。

Claude 报告称“CDC 同步器覆盖 ROI 坐标、字符框坐标、识别结果”，但当前 `ac620_csk.v` 中没有看到相关 2-FF 同步器、toggle handshake、dual-clock FIFO 或 shadow register 机制。

修改要求：

1. `roi_tracker`、`roi_binarizer`、`char_segmenter` 应与 DVP 处理链保持在 `cmos_pclk` 域，除非有明确 CDC。
2. 从 `cmos_pclk` 到 `VGA_DCLK` 的 overlay 信息不能对多位坐标做简单散乱同步。建议使用：
   - `cmos_pclk` 域在 frame_end 后锁存一组完整 ROI/char/result shadow registers；
   - 用 toggle/event bit 跨到 `VGA_DCLK`；
   - `VGA_DCLK` 域检测 toggle 后一次性采样稳定 shadow registers，或使用 dual-clock FIFO。
3. 所有跨域信号必须在代码里可见，文档里列出时钟域和 CDC 策略。

验收标准：

- `ac620_csk.v` 或独立 `cdc_*` 模块中可看到明确 CDC。
- STA 不再把错误跨域当普通同步路径分析。
- overlay 坐标不会在一帧中途撕裂。

### P0-3：OCR 模块当前设计仍不满足实时因果关系

证据：

- `F:\fpga\rtl\lpr\char_normalizer.v:49-65`
- `F:\fpga\rtl\lpr\char_normalizer.v:115-183`
- `F:\fpga\rtl\lpr\char_segmenter.v:57-77`

`char_normalizer` 依赖 `chars_valid` 和字符框坐标，在像素流经过时做累积。但 `char_segmenter` 是在 `frame_end && roi_valid` 后才输出字符框和 `chars_valid`。也就是说，本帧像素已经走完后，字符框才产生。当前 `char_normalizer` 即使接回顶层，也无法在同一帧中用刚产生的 char boxes 去采样已经过去的像素。

另外，`char_normalizer` 的 RAM 只写 1，没有看到每帧清零逻辑：

```verilog
if (we_0) ram_0[waddr_0] <= 1'b1;
```

这会导致前一帧置位残留到后续帧。

`ocr_controller` 还存在 FSM 卡死风险：

- `F:\fpga\rtl\lpr\ocr_controller.v:79-97`
- `F:\fpga\rtl\lpr\ocr_controller.v:123-125`

`ST_MATCH` 中 `char_state` 从 1 变成 2 后，没有稳定进入 `ST_WAIT` 的路径；末尾的状态转换条件依赖旧值和 `matcher_start` 旧值，容易停在 `ST_MATCH`。

修改要求：

1. OCR 方案必须明确采用“上一帧 ROI/char boxes 采样下一帧”或“缓存 ROI 后重采样”二选一。
2. 如果采用上一帧采样下一帧：
   - 第 N 帧定位和分割；
   - 第 N+1 帧根据上一帧 char boxes 采样 7 字符 bitmap；
   - 第 N+1 帧结束后进行 OCR；
   - 第 N+2 帧 overlay 稳定结果。
3. `char_normalizer` RAM 每帧采样前必须清零，或使用双缓冲/写入 0 覆盖全 512 地址。
4. 不要输出 7 个 512-bit 并行大总线作为最终接口。建议改为顺序输出接口：
   - `norm_char_idx`
   - `norm_bit_addr`
   - `norm_bit`
   - `norm_char_valid`
   - 或逐字符输出 512-bit，但同一时间只输出一个字符。
5. 给 `ocr_controller` 单独写 testbench，验证它能从 `norm_valid` 开始完成 6 个 ASCII 字符匹配并拉高 `result_valid`。

### P0-4：当前资源瓶颈判断需要修正

Claude 报告中说 `projection_locator` 和 `line_buffer_3x3` 都是主要资源问题。综合报告显示：

`line_buffer_3x3` 已经推断为 M9K：

```text
line_buffer_3x3:u_lb : 35 LE, 156 registers, 12800 memory bits
line_buf0_rtl_0 : 6400 memory bits, ALTSYNCRAM M9K
line_buf1_rtl_0 : 6400 memory bits, ALTSYNCRAM M9K
```

`projection_locator` 才是当前最大问题：

```text
projection_locator:u_pl : 19889 LE, 14165 registers, 0 memory bits
```

修改要求：

1. 第二轮不要把 `line_buffer_3x3` 当首要目标，它已经进入 M9K。
2. 优先重构 `projection_locator`。
3. 后续每次优化都用 `map.rpt` 的 hierarchy resource 表验证，不要只根据代码形态推断。

### P0-5：`projection_locator` 需要架构重写，而不是只加 `ramstyle`

证据：

- `F:\fpga\rtl\lpr\projection_locator.v:112-114`
- `F:\fpga\rtl\lpr\projection_locator.v:125-176`

当前代码仍有数组读改写和扫描时组合式数组读取：

```verilog
row_cnt[pix_y] <= row_cnt[pix_y] + 10'd1;
col_cnt[pix_x] <= col_cnt[pix_x] + 10'd1;
...
if (row_cnt[scan_idx] >= ROW_THRESHOLD) ...
if (col_cnt[scan_idx] >= COL_THRESHOLD) ...
```

这会导致 Quartus 将 `row_cnt/col_cnt` 作为大量寄存器和组合逻辑实现。

推荐架构：

1. **取消 row_cnt RAM。** 行投影不需要 600 深度 RAM。用当前行累加器即可：
   - 在 `pix_valid` 且 `candidate` 时 `line_candidate_count++`；
   - 在 `line_end` 或 `pix_x == IMG_W-1` 时，根据 `line_candidate_count >= ROW_THRESHOLD` 在线更新 row span；
   - 每行结束后清零 `line_candidate_count`；
   - frame_end 时已经得到 `best_row_start/best_row_end`。

2. **col_cnt 使用 M9K RAM 或降采样列投影。**
   - 列投影可以保留 800×10 RAM，但必须用同步读写 FSM。
   - 因为同一列在一行内不会连续访问，读改写的一周期延迟可通过 `x_d1/candidate_d1` 管线处理。
   - 如果仍难以推断 BRAM，可将列分辨率降到 400 或 200 bins，例如 `col_bin = pix_x[10:1]`，课程演示足够。

3. **清零策略。**
   - 不建议在 active frame 开头花 800/1400 周期清 RAM 后再开始采样，这会丢掉帧开头数据。
   - 更稳妥做法是双缓冲：本帧写 buffer A，同时扫描/清 buffer B；下一帧交换。
   - 简化版可接受丢前 1-2 行，但必须在文档中说明影响。

验收标准：

- `projection_locator` 资源降到 1000 LE 以下，最好 500 LE 以下。
- `map.rpt` 中 `projection_locator` 不再出现 14k registers。
- `projection_locator` 的定位 testbench 仍 PASS。

### P1-1：overlay ASCII 字符索引错误

证据：

- `F:\fpga\rtl\overlay\overlay_renderer.v:75`
- `F:\fpga\rtl\overlay\overlay_renderer.v:79-81`
- `F:\fpga\rtl\overlay\overlay_renderer.v:91-100`

当前 ASCII 区域跳过了中文字符的 16px：

```verilog
pix_x >= text_base_x + 11'd16
```

但 `char_idx` 仍按 `pix_x - text_base_x` 计算：

```verilog
wire [2:0] char_idx = (pix_x >= text_base_x) ? ((pix_x - text_base_x) >> 3) : 3'd0;
```

结果是 ASCII 第一格从 `char_idx=2` 开始，前两个字符被跳过，后面还会出现 3-bit 截断回绕。

修改要求：

```verilog
wire [10:0] ascii_x0 = text_base_x + 11'd16;
wire [2:0] char_idx = (pix_x >= ascii_x0) ? ((pix_x - ascii_x0) >> 3) : 3'd0;
```

并将 ASCII 区域长度改成 6 个字符，而不是“7 chars * 8px”：

```verilog
pix_x < ascii_x0 + 11'd48
```

如果要显示 7 位，则第 1 位中文用 `font_rom_cn_yu`，后 6 位 ASCII 用 `stable_ascii6`，不要混成 7 个 ASCII。

### P1-2：SDC 不能判定已修复

当前 full compile 在 Fitter 阶段失败，因此没有当前完整设计的 STA 结果。`output_files\ac620_csk.sta.summary` 时间早于失败的 full compile，不能作为当前代码通过证据。

另外，该旧 STA summary 仍显示 recovery negative slack：

```text
Slow 1200mV 85C Model Recovery 'pclk'
Slack : -3.882
```

修改要求：

1. 资源 fit 通过后再判断 SDC 是否修复。
2. 文档中必须区分：
   - 旧基线 STA；
   - 当前失败编译产生的 map/fit 报告；
   - 下一次 fit 成功后的真实 STA。
3. 不要把 stale `sta.summary` 当成当前版本通过依据。

### P1-3：仿真证据仍是旧的

`F:\fpga\sim\transcript` 仍是 2026-05-21 的 `tb_template_matcher` 输出，没有看到本轮新 testbench 结果。

当前新增/重写模块至少需要：

- `tb_pixel_counter`
- `tb_projection_locator` 更新版，覆盖清零、line_end、frame_start/frame_end
- `tb_overlay_renderer` 或简单像素点检查，覆盖中文后 ASCII 索引
- `tb_ocr_controller`
- `tb_char_normalizer`，特别验证 RAM 清零和跨帧采样策略

## 4. 已有修复可认可的部分

以下方向是正确的，但仍需后续验证：

1. `OV5640_SDRAM` 暴露 `DVP_VSYNC/DVP_HREF/DVP_CLKEN/DVP_DATA`，方向正确。
2. `key_next_n` 接入顶层和 QSF，方向正确。
3. `projection_locator` 的 row/col 清零越界问题已经从单一 clear 状态拆开，方向正确。
4. `overlay_renderer` 删除 `ascii_addr/ascii_row` 并实例化 `font_rom_cn_yu`，方向正确。
5. `template_matcher` 从 512-bit 组合 popcount 改为 byte-sequential，方向正确，但需要 testbench 复验。
6. `line_buffer_3x3` 当前已推断为 M9K，这是已经达成的优化点。

这些不能抵消 P0 问题，但可以保留。

## 5. 第二轮返工建议顺序

请 Claude Code 按下面顺序施工：

1. **先提交或明确保留当前返工状态。**
   - 当前工作树不干净。可以先建一个 WIP commit，或者明确保持未提交，但不要再说 clean。

2. **重构 `projection_locator`。**
   - 取消 row RAM，改为在线行 span 统计。
   - col histogram 改为 M9K 同步读写，必要时列降采样。
   - 每改一次就 full compile 或至少 analysis & synthesis，确认资源。

3. **修正 clock domain。**
   - DVP 处理链统一 `cmos_pclk`。
   - overlay 信息跨到 `VGA_DCLK` 必须用 shadow register + toggle handshake 或 FIFO。
   - 不要用 50MHz `clk` 夹在中间接收 pclk 域结果。

4. **修正 debug mux 策略。**
   - 如果不能对齐 DVP debug mask 与 VGA 显示帧，就不要显示未对齐 mask。
   - 可先做：原图、VGA 灰度、ROI overlay、字符框 overlay。

5. **修正 overlay ASCII 索引。**
   - 中文 16px + 后 6 位 ASCII，索引从 `text_base_x + 16` 开始。

6. **重新设计 OCR 帧时序。**
   - 选择“上一帧 char boxes 采样下一帧”或“ROI 缓存”。
   - 加 RAM 清零/双缓冲。
   - 修正 `ocr_controller` FSM。
   - 先用仿真证明，再接顶层。

7. **重新 full compile。**
   - 必须 fit 成功。
   - 必须报告 `flow.rpt`、`fit.summary`、`map.rpt` 资源层级、`sta.summary`。

8. **补仿真。**
   - 不要只保留旧 transcript。
   - 每个新增模块至少有一个可运行 testbench。

## 6. 给 Claude Code 的下一轮提示词

可以直接使用：

```text
请阅读 F:\fpga\codex_review_feedback\2026-05-22_codex_rework_review_report.md。

Codex 第二轮复审结论：当前返工不通过。方向有进展，但仍存在 P0 阻塞。

请优先处理以下问题：
1. 当前 git 工作树不干净，不要继续声称 P2 clean；先做 WIP commit 或在报告里明确未提交状态。
2. 资源瓶颈不是 line_buffer_3x3。map.rpt 显示 line_buffer 已推断为 M9K；真正瓶颈是 projection_locator，约 19,889 LE / 14,165 registers。请优先重构 projection_locator。
3. projection_locator 建议取消 row RAM，用在线 line_candidate_count 统计行 span；col histogram 改为同步 M9K RAM，必要时列降采样。
4. 修复顶层 CDC：roi_tracker 不要用 50MHz clk 接收 cmos_pclk 域信号；overlay 坐标跨到 VGA_DCLK 必须用 shadow register + toggle handshake 或 FIFO。
5. debug mux 目前 edge/binary/candidate 仍是 0，不能说已接真实调试链路。若 mask 无法与 VGA 帧对齐，请降级为 overlay-only debug。
6. 修复 overlay_renderer 的 ASCII char_idx 偏移：中文占 16px，后 6 位 ASCII 应从 text_base_x+16 开始索引。
7. OCR 当前仍有因果问题：char_segmenter 在 frame_end 才输出字符框，char_normalizer 无法用它采样同一帧像素。请改为上一帧 char boxes 采样下一帧，或做 ROI 缓存；同时加 RAM 清零/双缓冲并修正 ocr_controller FSM。
8. 修复后必须重新跑仿真和 Quartus full compile；fit 成功后再讨论 STA。不要使用旧 sta.summary 作为当前版本通过证据。

最终交付请给出：
- git status
- commit 列表
- 新增 testbench 输出
- flow.rpt / fit.summary / map.rpt 资源摘要
- sta.summary 摘要
- 仍待硬件验证项
```

