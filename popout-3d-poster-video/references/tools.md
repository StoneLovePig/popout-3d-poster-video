# 依赖工具与替换方案

每个环节都有首选工具和可接受的替代路径。**缺工具时不要凭记忆写参数**，先 `tool_search` 查到真实 schema 再调用；参数名、模型值不同宿主可能不同，以工具实际返回为准。

## 1. 抠图（去背景）

| | 内容 |
|---|---|
| 首选 | `mediakit-cli image remove-image-background`（`byted-mediakit-image` 技能） |
| 关键参数 | `--image-url`（可直接传本地绝对路径）、`--scene general`（人物）/ `product`（产品玩偶）、`--need-crop-background=true`（裁到主体边界） |
| 输出 | CLI 返回的真实图片链接，直接用于后续生图与交付 |
| 替换 | ① 即梦画布 / 豆包创作里的抠图；② ImageMagick 近似色抠图 + 手工修补边缘；③ 在线 remove.bg 类服务 |
| 验收 | 透明底干净、无原底色描边、主体不缺角 |

## 2. 生图

| 场景 | 首选 | 关键参数 | 替换 / 降级 |
|---|---|---|---|
| 有参考图（保角色/产品一致性） | `image_edit` | `model_version=seedream_5.0_pro`；`image_reference_url_list` 放透明底母版；宽高 1536×2048（3:4）；`prompt` 用中文引号标出要生成的文字 | 降级 `seedream_5.0_flash`（更快更省，细节略弱）、`seedream_4.5`；替换：即梦画布图生图、SD/MJ（需自备一致性手段） |
| 纯文生图（无参考图） | `image_gen` | 同上比例与文字规则 | 即梦、MJ、SD |
| 结果不可控 | 重写 prompt 而不是换模型 | 每轮只改一处 + 列「保持不变」清单 | 文字屡做不对时走第 4 节脚本兜底，不要继续重生图 |

生成图片里的文字必须用中文引号界定；生成结果按返回即交付，不筛选、不自行重生。

## 3. 视频

| 环节 | 工具 | 关键参数 |
|---|---|---|
| 图生视频（首尾帧驱动） | `image_to_video` | `model_version=seedance_2.0_fast`（默认）/ `seedance_2.0` / `seedance_2.5` / `seedance_2.5_flash`（后两者为会员模型、消耗更高，须用户明确指定才用）；`duration="5"`；`ratio="3:4"`；`image_reference_url_list=[空白首帧, 定稿海报]`，顺序不可换 |
| 仅文字生成 | `text_to_video` | 同模型与比例，无图片输入 |
| 有视频/音频参考 | `media_to_video` | 分别传入图片、视频、音频并说明各自职责 |
| 修改已有视频 | `video_edit` | 同一条成片最多成功调用一次 |
| 额度预估 | `video_token_compute` | `request_list=[{duration, model_version:"Seedance 2.0 Fast", resolution:"1080p"}]` |
| 生成确认 | `interaction_ask` | 封闭单选「确认生成 / 暂不生成」 |
| 交付 | RichMediaCard | 视频只能通过 `<RichMediaCard>{"refs":["<真实地址>"]}</RichMediaCard>` 交付 |

替换路径：即梦、剪映、可灵、Runway 等第三方视频工具（把空白首帧与定稿海报当首尾帧上传，prompt 沿用 `references/prompts.md` 第 4 段）；第三方工具若无首尾帧能力，就只传首帧并在 prompt 里写明“最后一帧应到达的状态”。

## 4. 排版与后期

| 用途 | 首选 | 替换 |
|---|---|---|
| 标题统一排版 | `scripts/typeset_title.sh`（需 ImageMagick 7，`magick`） | Python Pillow 逐字符绘制；HTML + 无头浏览器截图 |
| 裁切、缩放、缩略图 | `magick` | `sips`（macOS 自带）、ffmpeg |
| 视频转码 / 取帧 / 做预览 | `ffmpeg`（h264 才能在各端直接播放） | 系统自带 QuickTime 导出 |

## 5. 素材与交付链路

| 用途 | 工具 |
|---|---|
| 本地图片转公网 URL（工具只收 URL 时） | `FileBatchUpload` |
| 图片交付 | RichMediaCard（不要用 Markdown 图片语法） |
| 视频交付 | RichMediaCard（不要用裸链接） |
| 非媒体产物（脚本、文档） | 本地文件 / 仓库 |

## 6. 环境自检清单

跑之前先确认：`magick -version` 是否 7.x、`ffmpeg` 是否可用、`mediakit-cli` 是否已登录、生图与生视频工具是否能查到 schema、剩余额度是否够一条 5 秒视频。
