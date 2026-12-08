# 视频生成：确认与交付步骤

海报定稿、空白首帧已生成之后执行。任何一步顺序错误都算违规。

## 1. 展示参数（普通文本，不用表格）

开场白一句交代要做什么，然后：

```
视频生成参数确认
- 模型：seedance 2.0 fast
- 时长：5 秒
- 比例：3:4（与海报一致）
- 条数：1 条
- 分辨率：1080p
```

之后用自然语言写画面内容（空镜 → 人物入画 → 推向镜头 → 定格）与素材用途（第 1 张空白首帧提供背景与文字，第 2 张定稿海报作为结束画面与外观参照）。不写工具名、接口字段、资源句柄。

## 2. 预估消耗

`video_token_compute`：`request_list=[{duration:5, model_version:"Seedance 2.0 Fast", resolution:"1080p"}]`。返回示例：“本次视频生成将使用免费额度，会消耗 952 额度”。把额度和额度类型原样带进下一步的问题。

## 3. 确认

`interaction_ask` 封闭单选，只有一个问题：

> 确认是否生成视频？本次预计消耗 952 免费额度。

选项「确认生成」「暂不生成」，`description` 留空。没有「确认生成」不得调用视频工具。

## 4. 派发

`create_agent(agent_type="OrganizerAgent")`，hint 至少包含：

- 工具 `image_to_video`，`model_version=seedance_2.0_fast`，`duration="5"`，`ratio="3:4"`，`video_name`
- `image_reference_url_list` 顺序与各自职责（第 1 张空白首帧、第 2 张定稿海报），标注“顺序不可调换”
- 完整 prompt 原文
- 交付：拿到真实视频地址后用 `<RichMediaCard>{"refs":["<地址>"]}</RichMediaCard>` 直接交付，前面一句简短说明；禁止裸链接、占位地址
- 必须全部交付：不审片、不筛选、不重新生成、不向用户提问、不追加后续生成

## 5. 收尾

Organizer 完成后用户已直接收到成片，主 Agent 不再重复交付或总结；用户提出修改时，唤醒同一个 Organizer 继续，而不是新建。
