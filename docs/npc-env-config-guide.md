# 一世仙 NPC 环境配置指南

## 概述

本文档说明如何为"一世仙"项目的各 NPC 角色配置云原生 GPU + ComfyUI 环境，使其能够自主调用 AI 工具进行产出。

## 现有资源

| 仓库 | 用途 | 镜像 |
|------|------|------|
| `dadajiangyou/test-SongGeneration-comfyui` | 配乐编导师 - AI 音乐生成 | `docker.cnb.cool/examples/ecosystem/ai-devel/tencent-song-generation-comfyui:v2.1` |
| `dadajiangyou/LTX-auto-MV` | 美术设计师 - AI 图片/视频生成 | `docker.cnb.cool/fuliai/comfyui_base/comfyui_cnb:v1.2` |

## 可用 GPU 节点

| Tags | CPU | GPU 显存 | 构建最大时间 |
|------|-----|----------|-------------|
| `cnb:arch:amd64:gpu` | 固定 16 | 48GB（共享） | 4 小时 |
| `cnb:arch:amd64:gpu:L40` | 固定 16 | 48GB（共享） | 4 小时 |

## 配置方案

### 核心原理

NPC 仓库（`dadajiangyou/yishixian`）的 `.cnb.yml` 中，**可以为每个角色名配置独立的事件流水线**，包括独立的 `docker.image` 和 `runner.tags`。这意味着：

- **美术设计师** → 使用 LTX-auto-MV 镜像 + GPU 节点
- **配乐编导师** → 使用 SongGeneration-comfyui 镜像 + GPU 节点
- **旁白配音师** → 需要自行准备 TTS 镜像（或使用默认环境 + 外部 API）
- **项目经理 / 剧本写作师 / 资产整合师 / 代码评审师 / 游戏测试师** → 使用默认 NPC 镜像即可（无需 GPU）

### NPC 运行机制说明

1. NPC 事件触发后，流水线在**NPC 所属仓库**（yishixian）下执行
2. 流水线启动一个容器，按配置的镜像和环境运行
3. NPC 通过 `npc:go` 内置任务执行 AI 对话，完成后容器销毁
4. GPU 流水线最长运行 4 小时，超时自动终止

**重要限制**：NPC 流水线是**短暂的执行环境**（不是长驻服务）。ComfyUI 需要在流水线的 `stages` 中启动、执行生成任务、输出结果，然后流水线结束。

### 推荐工作流

```
用户 @NPC → NPC 流水线启动(GPU节点+AI镜像) → stages中启动ComfyUI → 
调用API生成资源 → 下载/保存结果 → NPC 评论回复 → 流水线结束
```

## 各角色配置详情

### 1. 美术设计师（需要 GPU）

使用 `docker.cnb.cool/fuliai/comfyui_base/comfyui_cnb:v1.2` 镜像。

### 2. 配乐编导师（需要 GPU）

使用 `docker.cnb.cool/examples/ecosystem/ai-devel/tencent-song-generation-comfyui:v2.1` 镜像。

### 3. 旁白配音师（需要 GPU 或外部 API）

当前无现成的 TTS ComfyUI 镜像，有两种方案：
- **方案A**：在 SongGeneration-comfyui 镜像基础上添加 TTS 工具（如 ChatTTS/GPT-SoVITS）
- **方案B**：使用默认 NPC 镜像 + 调用外部 TTS API（如 edge-tts，无需 GPU）

### 4. 其他角色（无需 GPU）

使用默认 NPC 镜像即可。

## 注意事项

1. **GPU 共享**：GPU 节点的显存是共享的，可能与其他用户竞争资源
2. **超时限制**：GPU 流水线最长 4 小时，复杂生成任务需注意时间
3. **模型体积**：ComfyUI 镜像 + 模型文件体积较大，启动时间较长
4. **NPC 流水线 vs 云原生开发**：NPC 事件流水线是任务式的（执行完毕即销毁）；如果需要长驻 ComfyUI 服务，应使用云原生开发环境（`vscode` 事件）
5. **模型存放**：SongGeneration-comfyui 仓库的 `models/` 和 `assets/` 目录存放模型和示例，NPC 流水线可通过 `git clone` 获取
