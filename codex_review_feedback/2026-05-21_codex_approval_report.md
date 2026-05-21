# GPT Codex Approval Report for Claude Code

审查对象：`F:\fpga` 下的 AC620 OV5640 车牌识别工程  
审查时间：2026-05-21  
审查方式：只读审查。未连接 AC620V2、OV5640、VGA 显示器；未运行会生成新产物的综合或仿真命令。  
审查结论：**不通过完整交付，需返工后复审。**

## 1. 总体结论

当前工程不能认定为“实时车牌识别系统已完成”。它目前更准确的状态是：

- OV5640 + SDRAM + VGA 厂家基线工程仍可综合。
- 若干 ISP/LPR/OCR RTL 原型模块已经放入工程目录。
- 部分模块级 testbench 和文档已经存在。
- 但识别流水线没有接入顶层实时视频链路，调试模式也没有真实按键输入，因此上板后无法完成实时车牌定位、分割、识别和叠加显示。

Claude Code 必须先修复下面的阻塞问题，再继续扩展功能或宣称任务完成。

## 2. 阻塞问题

### P0-1：顶层没有接入 ISP/LPR/OCR 流水线

证据：

- `F:\fpga\rtl\top\ac620_csk.v:55-70`

当前顶层中关键识别信号全部被常量绑死：

- `gray_dbg = 8'd0`
- `edge_dbg = 1'b0`
- `binary_dbg = 1'b0`
- `candidate_dbg = 1'b0`
- `roi_valid = 1'b0`
- `chars_valid = 1'b0`
- `stable_valid = 1'b0`
- `stable_ascii6 = 48'd0`

同时，`rgb565_to_gray`、`line_buffer_3x3`、`sobel_edge`、`plate_pixel_classifier`、`projection_locator`、`roi_tracker`、`roi_binarizer`、`char_segmenter`、`char_normalizer`、`template_matcher`、`result_stabilizer` 等模块没有在顶层实例化。

`F:\fpga\output_files\ac620_csk.flow.rpt` 显示最终资源仍为 `1,361 / 10,320 LE`，与基线文档记录一致，进一步说明识别链路没有进入最终综合后的硬件。

修改要求：

1. 将厂家 `OV5640_SDRAM` 内部的 `cmos_frame_vsync`、`cmos_frame_href`、`cmos_frame_data`、`cmos_frame_clken` 暴露到顶层，或在不破坏基线显示路径的情况下增加识别 side-channel 输出端口。
2. 在 `cmos_pclk` 域接入实时处理流水线：
   - RGB565 -> grayscale
   - line buffer 3x3
   - Sobel edge
   - plate pixel classifier
   - projection locator
   - ROI tracker
   - ROI binarizer
   - char segmenter
3. 明确从 `cmos_frame_clken/href/vsync` 生成 `pix_x/pix_y/frame_start/frame_end` 的计数逻辑。
4. 将真实 `gray/edge/binary/candidate/roi/chars/result` 信号接入 `debug_video_mux` 和 `overlay_renderer`。
5. 复查综合报告，确认这些模块真实出现在最终层次结构中，而不是只被 QSF 读入。

验收标准：

- `rg` 能在顶层或系统集成模块中看到上述模块实例。
- 综合资源明显高于基线 1,361 LE。
- `output_files\ac620_csk.map.rpt` 中能看到 ISP/LPR 模块被 elaborated 到顶层层次。
- overlay 模式不是常量空输出。

### P0-2：调试模式无法切换

证据：

- `F:\fpga\rtl\top\ac620_csk.v:41-46`
- `F:\fpga\output_files\ac620_csk.map.rpt` 中 `debug_mode_ctrl` 的寄存器被优化为 stuck constant。

当前代码：

```verilog
debug_mode_ctrl u_debug_mode_ctrl (
    .clk(clk),
    .rst_n(reset_n),
    .key_next_n(1'b1),
    .debug_mode(debug_mode)
);
```

`key_next_n` 被固定为 `1'b1`，所以 `debug_mode` 永远停在默认模式。上板后无法切换灰度、边缘、二值、候选点和叠加模式。

修改要求：

1. 在顶层端口中加入真实按键输入，例如 `key_next_n`。
2. 在 QSF 中绑定到 AC620V2 可用按键引脚，确认电平极性。
3. 增加按键消抖或确认现有同步逻辑足够。
4. 如果暂时不接物理按键，至少提供可综合的拨码开关/参数输入方案，但最终演示必须能现场切换模式。

验收标准：

- `debug_mode_ctrl` 寄存器不再被综合优化为 stuck constant。
- 调试模式 0..5 均可通过真实输入切换。

### P0-3：OCR 控制链路缺失

证据：

- 顶层未实例化 `char_normalizer`、`template_matcher`、`result_stabilizer`。
- `F:\fpga\rtl\lpr\char_normalizer.v:62-96`

当前 `char_normalizer` 在 `frame_end` 之后才开始 512 周期生成 `norm_bits`，但它仍然依赖当前实时流上的 `pix_x/pix_y/binary`。没有字符 ROI 缓冲，也没有二次扫描能力，因此无法从已经过去的一帧中重新采样字符。

修改要求：

必须二选一实现：

方案 A：流式字符采样

- 在当前帧扫描过程中，同时维护 7 个字符窗口的 16x32 网格累积。
- 当像素位于某个字符 box 对应的网格 cell 内时，更新该 cell。
- 帧结束后直接得到 7 个 `norm_bits`。

方案 B：小型 ROI/字符缓存

- 将 ROI 或单字符二值图缓存到 RAM。
- `frame_end` 后从缓存中重采样到 16x32。

不允许继续使用“frame_end 后读取已经不存在的实时像素”的方案。

验收标准：

- 有明确的 7 字符 OCR 控制 FSM。
- 能依次触发 7 次模板匹配并拼出 `result_ascii6`。
- `result_stabilizer` 输入来自真实 OCR 结果，而不是常量。
- 新增至少一个系统级 testbench，覆盖从 ROI 二值字符到最终 `stable_ascii6` 的路径。

### P1-1：`projection_locator` 清零状态存在数组越界

证据：

- `F:\fpga\rtl\lpr\projection_locator.v:33-35`
- `F:\fpga\rtl\lpr\projection_locator.v:88-92`

`row_cnt` 范围为 `0..IMG_H-1`，默认 `0..599`；`col_cnt` 范围为 `0..IMG_W-1`，默认 `0..799`。但 `ST_CLEAR` 用同一个 `clear_idx` 同时访问：

```verilog
row_cnt[clear_idx] <= 10'd0;
col_cnt[clear_idx] <= 10'd0;
```

当 `clear_idx` 为 600..799 时，`row_cnt[clear_idx]` 越界。

修改要求：

1. 分离 `row_clear_idx` 和 `col_clear_idx`，或在单一计数器下分别加边界判断。
2. 增加 testbench 覆盖完整清零周期，而不是只覆盖理想定位输出。
3. 检查 `pix_x/pix_y` 输入是否可能越界，必要时增加边界保护。

验收标准：

- ModelSim 编译不出现数组越界相关 warning。
- testbench 覆盖 `IMG_W > IMG_H` 的完整清零路径。

### P1-2：时序报告不是完全通过

证据：

- `F:\fpga\output_files\ac620_csk.sta.summary:21-23`
- `F:\fpga\output_files\ac620_csk.sta.rpt` 中存在 `Timing requirements not met`
- `F:\fpga\output_files\ac620_csk.sta.rpt` 中存在 generated clock 缺失、clock uncertainty 缺失、设计未完全约束等信息。

当前最坏 recovery slack 出现负值：

```text
Slow 1200mV 85C Model Recovery 'pclk'
Slack : -0.069
TNS   : -0.897
```

修改要求：

1. 不要只报告 Quartus `0 errors`，必须同时报告 STA 结果。
2. 复查 baseline SDC，补齐 PLL generated clocks 或使用 Quartus 推荐的 derive clock 约束。
3. 处理 `oVGA_HS` 被识别为 clock 但未约束的问题，评估是否应改为 clock enable 风格或显式约束。
4. 新增 LPR 逻辑后重新跑 full compile 和 timing analyzer。

验收标准：

- STA summary 中 setup/hold/recovery/removal 均无负 slack，或对无法消除的 baseline warning 给出可接受解释。
- 文档中明确列出 timing 结果，而不是只列 error count。

### P1-3：overlay 中文字符 ROM 未实际使用

证据：

- `F:\fpga\rtl\overlay\overlay_renderer.v:120`
- `F:\fpga\rtl\overlay\overlay_renderer.v:130-136`
- `F:\fpga\rtl\top\ac620_csk.v:141-142`

当前第 1 位省份字符使用 `8'hd3` 作为 placeholder，但 overlay 只实例化 `font_rom_ascii`。`font_rom_cn_yu` 虽然在 QSF 中加入，但没有在 overlay 中实际参与渲染。`ascii_addr/ascii_row` 端口也没有实际作用，还引入了 latch warning。

修改要求：

1. 删除无用的 `ascii_addr/ascii_row` 端口，或真正接入外部 ROM。
2. 若要显示“渝”，在 overlay 中实例化并使用 `font_rom_cn_yu`，按 16x16 或 16x24 区域绘制。
3. 为 `disp_char` 的 case 添加 default，消除 latch。
4. 去掉未赋值导致的 `ascii_addr` latch。

验收标准：

- 综合报告不再出现 `overlay_renderer.v` 的 latch warning。
- overlay 能显示省份字符和后 6 位 ASCII。

### P2-1：工作树不干净

证据：

```text
git status --short
 M ac620_csk.qsf
```

`ac620_csk.qsf` 在最后提交后还有未提交修改，主要是 partition 相关设置：

- `PARTITION_HIERARCHY`
- `PARTITION_NETLIST_TYPE`
- `PARTITION_FITTER_PRESERVATION_LEVEL`
- `PARTITION_COLOR`

修改要求：

1. 判断这些 QSF 修改是否需要保留。
2. 如果需要保留，提交为明确 commit。
3. 如果不需要保留，经用户确认后移除。
4. 后续每次交付必须保证源码、QSF、SOF、报告之间版本一致。

验收标准：

- `git status --short --untracked-files=all` 干净，或只剩下明确说明的审查报告文件。

## 3. 仿真覆盖不足

现有 testbench 只证明部分模块在简化输入下能运行，不证明系统能实时识别车牌。

已看到的覆盖：

- `tb_rgb565_to_gray`
- `tb_sobel_edge`
- `tb_projection_locator`
- `tb_char_segmenter`
- `tb_template_matcher`

不足：

1. 没有顶层或系统级视频流 testbench。
2. 没有覆盖 `CMOS_Capture_RGB565 -> ISP -> LPR -> OCR -> overlay/debug mux`。
3. `tb_template_matcher` 使用全 0 输入，只能证明 ROM 非空和 matcher 能遍历模板，不能证明真实字符识别正确。
4. `roi_binarizer`、`roi_tracker`、`char_normalizer`、`result_stabilizer` 没有独立或集成仿真。
5. 没有测试 7 位完整车牌字符串拼接和稳定输出。

补充要求：

- 新增一个可运行的系统级仿真，至少使用合成的 800x600 小场景或简化尺寸参数，输入蓝底车牌区域和 7 个二值字符，验证最终 ROI、字符 box、OCR 输出。
- 对 `char_normalizer` 单独补 testbench，必须验证 16x32 输出与输入字符图案对应。
- 对 `result_stabilizer` 补 testbench，验证连续 N 帧稳定后才输出。

## 4. 建议的返工顺序

请 Claude Code 按以下顺序修复，不要先做新扩展：

1. 清理版本状态，确认 `ac620_csk.qsf` 未提交修改的处理方式。
2. 修复 `projection_locator` 数组越界。
3. 给 `debug_mode_ctrl` 接真实板卡输入。
4. 暴露厂家基线中的 `cmos_frame_*` 信号，建立 `pix_x/pix_y/frame_start/frame_end`。
5. 将 ISP + plate candidate + projection + ROI tracker 接入顶层。
6. 接入 debug mux，使灰度、边缘、候选点模式显示真实处理结果。
7. 重新设计字符正规化和 OCR 控制 FSM。
8. 接入 overlay，使 ROI box、字符 box、识别结果来自真实流水线。
9. 消除 overlay latch warning。
10. 补系统级仿真和 OCR 单元仿真。
11. 重新 full compile，并在文档中报告 error、warning、资源、STA slack。
12. 最后再进行扩展 A/C 的距离和光照适应。

## 5. 复审通过标准

返工后，Claude Code 必须提供以下证据：

1. `git status --short --untracked-files=all` 输出。
2. `git log --oneline -5` 输出。
3. 所有新增/修改模块列表。
4. 顶层集成说明，明确每个关键模块的时钟域。
5. 所有 testbench 的完整运行命令和 PASS 输出。
6. Quartus full compilation 输出摘要。
7. `output_files\ac620_csk.flow.rpt` 的资源摘要。
8. `output_files\ac620_csk.sta.summary` 的 slack 摘要。
9. 仍无法上板验证时，明确标注硬件验证为 PENDING，不得宣称硬件功能完成。

## 6. 给 Claude Code 的执行提示词

可以直接使用下面这段作为下一轮 Claude Code 提示词：

```text
请先阅读 F:\fpga\codex_review_feedback\2026-05-21_codex_approval_report.md。

这是 GPT Codex 对当前 AC620 OV5640 车牌识别工程的审批报告。当前结论是不通过完整交付。请不要继续做新功能扩展，先按报告中的 P0/P1/P2 问题逐项修复。

关键目标：
1. 顶层必须真实接入 ISP/LPR/OCR 流水线，不能继续用常量绑死识别信号。
2. 调试模式必须接真实按键或可综合输入，不能固定 key_next_n=1'b1。
3. 修复 projection_locator 数组越界。
4. 重新设计 char_normalizer/OCR 控制，不能在 frame_end 后读取已经不存在的实时像素。
5. 修复 overlay 中文字符和 latch warning。
6. 补系统级仿真和必要单元仿真。
7. 重新 Quartus full compile，并报告资源和 STA slack，不能只报告 0 errors。

执行要求：
- 先处理 git 工作树状态，说明 ac620_csk.qsf 的未提交修改是否保留。
- 每完成一个阻塞项就运行对应仿真或只读检查。
- 不要覆盖用户无关修改。
- 最终给出 commit 列表、仿真命令输出、Quartus 编译摘要、STA 摘要和仍待硬件验证项。
```

