---
name: popout-3d-poster-video
description: 把「一张人物图 + 一张产品/机器人/吉祥物图」做成裸眼 3D「主体冲出画面」商业海报，并把定稿海报转成 5 秒动态海报视频（空白首帧 → 主体入画 → 推向镜头 → 定格定稿）。当用户说“冲击力海报”“出屏感海报”“裸眼 3D 海报”“把人物和产品做成海报再做成视频”“海报动态化”“二头身 IP 海报视频”时使用；也用于修复 AI 生图把中文「和」做得比英文字母小一号、或整行大标题被裁切的问题。
---

# 裸眼 3D 出屏海报 + 动态海报视频

## 适用输入

- 一张人物/角色素材图（最好同底色），一张产品/机器人/玩偶素材图。
- 用户给的版式诉求：大标题文案、副标题或角落小字、人物与产品的动作关系。

## 依赖工具（缺一个都要先看替换方案）

| 环节 | 首选工具 | 关键参数 |
|---|---|---|
| 抠图 | `mediakit-cli image remove-image-background` | `--image-url`（可传本地路径）、`--scene general|product`、`--need-crop-background=true` |
| 生图（保角色/产品一致） | `image_edit` | `model_version=seedream_5.0_pro`、1536×2048（3:4）、参考图放透明底母版 |
| 生图（纯文生图） | `image_gen` | 同比例与文字规则 |
| 图生视频 | `image_to_video` | `seedance_2.0_fast`、`duration="5"`、`ratio="3:4"`、参考图顺序＝首帧→定稿 |
| 额度预估 | `video_token_compute` | `duration`、`model_version`、`resolution` |
| 生成确认 | `interaction_ask` | 封闭单选「确认生成 / 暂不生成」 |
| 本地图转 URL | `FileBatchUpload` | 工具只收 URL 时使用 |
| 交付 | RichMediaCard | 图片与视频都用它，不用 Markdown 图片语法或裸链接 |
| 排版 / 转码 | `magick`（ImageMagick 7）、`ffmpeg` | 标题重排、缩略图、h264 转码 |

**替换与降级**（换模型、缺工具、第三方工具怎么接）见 [references/tools.md](references/tools.md)：生图可降 `seedream_5.0_flash` / `seedream_4.5`，视频可换 `seedance_2.0` / `2.5`（会员模型、消耗更高，须用户明确指定）或即梦、剪映、可灵等第三方；排版可换 Pillow 或 HTML 截图。

调用前用 `tool_search` 核对真实 schema，不要凭记忆写参数名；模型标识与返回字段以工具实际返回为准。

## 输入不足时（先停，不要补写）

- 缺人物图或产品图：只说明缺哪一张、需要什么，请用户补；不要用通用 Q 版角色或类似玩偶顶替。
- 缺标题文案或小字：复述用户上一轮的原话确认，不自行编品牌名、价格、卖点或 slogan。
- 素材模糊、被裁断、带水印：说明后果（抠图会缺角、成品会糊、贴图感重），请用户换图。
- 要求与硬约束冲突（例如既要标题拆成两行、又要完整不裁）：指出冲突并给一个可执行取舍，不擅自二选一。
- 生图或生视频工具不可用、额度不足：如实说明失败原因与所需额度，不伪造产物、不拿占位图当结果。

## 全流程

1. **抠图**：两张素材各自去背景，得到透明底母版（人物 `scene=general`，产品 `scene=product`）。用 `mediakit-cli image remove-image-background`，本地路径可直接作 `--image-url`；`--need-crop-background=true` 会裁到主体边界。抠完必须目检：无残缺、无原底色描边。
2. **出海报**：用 `image_edit`（`model_version=seedream_5.0_pro`，3:4，如 1536×2048）以两张透明底图为参考，按 [references/prompts.md](references/prompts.md) 的海报 brief 模板写 prompt。一次给全：角色锁定项、动作关系、出屏手法、背景、标题规则、禁止项。
3. **迭代修正**：每轮只改用户点名的部分，prompt 开头写“只改 X，其余保持完全不变”，并列出“保持不变”清单。常见修正项写法见 [references/pitfalls.md](references/pitfalls.md)。
4. **标题兜底**：AI 生图几乎必然把中文「和」做得比英文字母小一号，或把整行文字裁掉一截。**不要反复重生图**，用 `scripts/typeset_title.sh` 自己排版：
   - 先让模型把原文字从底图上抹掉（“只删除顶部标题，修补成连续背景，其余不变”）；
   - 再用脚本按统一字高重排一整行标题 + 副标题。
5. **空白首帧**：把定稿海报交给 `image_edit`，要求“移除人物与产品、保留背景与全部文字原样、填补干净无残影”，得到视频起始画面。
6. **出视频**：`image_to_video`，参数见下；按 [references/video-flow.md](references/video-flow.md) 走确认与交付。

## 视频参数与流程（强约束）

- 默认 `seedance_2.0_fast`，5 秒，比例与海报一致（3:4），1 条，1080p。
- 素材顺序：**第 1 张＝空白首帧**（起始画面），**第 2 张＝定稿海报**（结束画面 + 角色外观参照），prompt 里明确写出第几张承担什么作用。
- 必须按此顺序执行，缺一步都是违规：
  1. 普通文本展示“视频生成参数确认”：模型 → 时长 → 比例 → 条数 → 分辨率，再写画面内容与素材用途；
  2. `video_token_compute` 取预估额度（`model_version` 传 “Seedance 2.0 Fast”）；
  3. `interaction_ask` 封闭单选：“确认是否生成视频？本次预计消耗 {额度} {免费/付费}额度。”，选项只有「确认生成」「暂不生成」；
  4. 用户选「确认生成」后 `create_agent` 派 OrganizerAgent 执行；hint 必须含：工具、全部参数、参考图顺序与职责、完整 prompt、RichMediaCard 逐项交付、禁止审片/筛选/重生成/再提问。
- 模型属性只在用户问及时说明；未经用户明确指定，不要自行改用 2.5 / 2.5 flash（会员模型，消耗更高）。

## 标题排版脚本

```bash
scripts/typeset_title.sh --plate 底图.png --out 成品.png \
  --parts "APING|和|AI" --cap 258 --baseline 340 --gap 56 \
  --orange "AI" --subtitle "一起探索新世界" --sub-y 420 --sub-size 46
```

- `--parts`：用 `|` 分隔的一整行标题，中英文自动识别并选用对应字体；所有部分等高（CJK 额外 ×1.04 并横向加粗以视觉等重）。
- `--cap` / `--baseline`：字高与基线位置（像素），先量底图的标题区再填。
- 整行超出 92% 画宽会自动等比缩小，避免被裁。
- 用 `--orange` 指定某一部分用产品同色渐变（默认白→冰蓝）。
- 依赖 ImageMagick 7（`magick`）。脚本已内置 `-colorspace sRGB -type TrueColorAlpha`，避免 gray 画布合成把整图降成灰度。

## 完成判据

- 海报：人物与产品身份、服装、配饰不变；产品完整且局部出框；近景产品、中景人物、远景背景的尺度差不小于 2 倍；标题一整行、同字高同字重、完整不裁。
- 视频：首帧是只有背景与文字的空镜，末帧与定稿海报一致，中间有推进与出屏动作；文字全程不抖动变形。
