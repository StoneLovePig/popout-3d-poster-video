# popout-3d-poster-video

<img src="avatar.png" width="120" align="right" alt="skill avatar">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

一句话：**两张图 → 一张裸眼 3D「冲出画面」商业海报 → 一条 5 秒动态海报视频。**

给人物/吉祥物 + 产品/机器人/玩偶两张素材，就能产出竖版 3:4、强透视出屏感、带统一大标题的海报，并把定稿海报变成「空白首帧入场 → 主体推向镜头 → 定格」的短视频。

适用于盲盒 IP、品牌吉祥物、产品玩偶、AI 机器人等需要冲击力主视觉的场合；也用于修 AI 生图最容易翻车的两件事：中文「和」被做得比英文字母小一号、整行大标题被画框裁掉一截。

## 案例展示

**APING 和 AI** —— 二头身 3D 人物 × 橙色 AI 机器人玩偶，真实城市户外背景，裸眼 3D 出屏。

| 定稿海报 | 视频首帧（空白海报） |
|---|---|
| ![海报](examples/aping-ai/poster-thumb.jpg) | ![首帧](examples/aping-ai/first-frame-thumb.jpg) |

5 秒动态海报（点击看原片）：

[![5 秒动态海报](examples/aping-ai/preview.gif)](examples/aping-ai/aping-ai.mp4)

完整案例记录见 [examples/aping-ai/case.md](examples/aping-ai/case.md)。

## 安装

把 `popout-3d-poster-video/` 整个文件夹放进你的 agent 技能目录即可，例如：

```text
<agent 工作区>/workspace/.user_skills/popout-3d-poster-video/
```

脚本依赖 **ImageMagick 7**（命令为 `magick`）。

## 触发方式

说出类似「冲击力海报」「出屏感海报」「裸眼 3D 海报」「把人物和产品做成海报再生成视频」「海报动态化」即可命中；也可以直接指定技能名。

## 里面有什么

```text
popout-3d-poster-video/
├── SKILL.md                  全流程与硬约束（依赖工具表、六步、视频确认流程、完成判据）
├── references/
│   ├── tools.md              各环节首选工具、关键参数与替换/降级方案
│   ├── prompts.md            四段可直接复用的 prompt：海报 brief / 擦字拿底图 / 空白首帧 / 图生视频
│   ├── pitfalls.md           「用户抱怨 → 根因 → 该怎么写」对照表
│   └── video-flow.md         视频参数展示、额度预估、确认、派发的具体步骤
└── scripts/
    └── typeset_title.sh      中文英文混排标题按统一字高重排
```

仓库根目录的 `examples/` 放案例素材，当前为 `examples/aping-ai/`。

## 核心手法

- **出屏感**：产品放最前景且比人物头大、局部冲出画框；人物中景；背景远景虚化。近中远三者尺度差不小于 2 倍。白色硬边框可以当「框内远、框外近」的空间参照；去掉白框后要靠浅景深 + 低机位仰拍 + 真实地面投影补回纵深感。
- **动作关系**：必须写清左右手（例如「左手，画面右侧」），写清手藏在物体背后、只露几条指尖还是完全不露，并禁止多余手指。
- **标题**：一整行、同字高同字重同基线、留足安全边距。AI 生图仍会做错时，别反复重生图——先擦掉原文字，再用 `scripts/typeset_title.sh` 排版。
- **视频**：首帧用「只有背景和文字」的空白海报，尾帧用定稿海报，生成器就能做出主体入场 + 推向镜头的效果。

标题排版示例：

```bash
scripts/typeset_title.sh --plate 底图.png --out 成品.png \
  --parts "APING|和|AI" --cap 258 --baseline 340 --gap 56 \
  --orange "AI" --subtitle "一起探索新世界" --sub-y 420 --sub-size 46
```

`--parts` 用 `|` 分段，中英文自动配字体并等高；`--orange` 让某一段用产品同色渐变；整行超出 92% 画宽会自动等比缩小。

## 用到的工具与替代方案

| 环节 | 首选 | 可替换 |
|---|---|---|
| 抠图 | mediakit-cli 去背景（scene=general / product） | 即梦或豆包内置抠图、ImageMagick 近似色抠图、remove.bg |
| 生图 | `image_edit`（seedream_5.0_pro，带参考图保一致性） | `seedream_5.0_flash`（更快更省）、`seedream_4.5`；纯文生图用 `image_gen`；第三方即梦 / SD / MJ |
| 视频 | `image_to_video`（seedance_2.0_fast，5 秒，首帧＋尾帧） | `seedance_2.0` / `2.5`（会员模型、消耗更高）；第三方即梦、剪映、可灵、Runway |
| 额度与确认 | `video_token_compute` → `interaction_ask` | — |
| 排版 / 转码 | ImageMagick 7、ffmpeg | Pillow、HTML 截图、sips |

细节、参数写法和降级路径见 [references/tools.md](popout-3d-poster-video/references/tools.md)。

## 注意

- 技能内不附带任何品牌素材与成片，实际使用请自备素材并确认授权。
- 生成的视频模型、额度消耗以你所用的宿主 agent 实际返回为准。
