# 一世仙 - NPC 资源配置指南

本文档说明如何为"一世仙"项目的各 NPC 角色配置云原生环境资源，使其能够自主调用 ComfyUI、GPU 等工具进行产出。

## 现有资源盘点

| 仓库 | 用途 | 当前状态 |
|------|------|---------|
| `dadajiangyou/yishixian` | 主项目仓库，含 NPC 角色定义 | ✅ 已配置 NPC 角色（.cnb/settings.yml）|
| `dadajiangyou/LTX-auto-MV` | LTX-2.3 ComfyUI 图像/视频生成（fork 自 xiaoguigui666） | 📦 已 fork，未配置流水线 |
| `dadajiangyou/test-SongGeneration-comfyui` | SongGeneration ComfyUI 音乐生成（fork 自 tencent） | 📦 已 fork，未配置流水线 |

## NPC 角色与工具环境对应关系

| NPC 角色 | 需要的工具环境 | 对应仓库 |
|----------|---------------|---------|
| 项目经理 | 无需特殊环境，使用默认 NPC 镜像即可 | yishixian（当前已配置） |
| 剧本写作师 | 无需特殊环境，使用默认 NPC 镜像即可 | yishixian（当前已配置） |
| **美术设计师** | **LTX-auto-MV（ComfyUI + GPU）** | LTX-auto-MV |
| **配乐编导师** | **SongGeneration-comfyui（ComfyUI + GPU）** | test-SongGeneration-comfyui |
| 旁白配音师 | TTS 工具（如 edge-tts），无需 GPU | yishixian（可扩展 Dockerfile） |
| 资产整合师 | Godot CLI + 资源管理工具 | yishixian（当前已配置） |
| 代码评审师 | 无需特殊环境 | yishixian（当前已配置） |
| 游戏测试师 | 无需特殊环境 | yishixian（当前已配置） |

## 配置方案

### 方案一：当前已配置的 NPC（无需 GPU）

以下角色在 `dadajiangyou/yishixian` 仓库中已正确配置，使用当前 Dockerfile（基于 node:22-bookworm-slim + cnb-cli + skills）即可：

- ✅ 项目经理
- ✅ 剧本写作师
- ✅ 资产整合师
- ✅ 代码评审师
- ✅ 游戏测试师

这些角色的 NPC 流水线已在 `.cnb.yml` 中配置，Dockerfile 已包含 cnb-cli 和 cnb-skill，可执行代码操作和平台交互。

### 方案二：需要 ComfyUI + GPU 的 NPC

**美术设计师** 和 **配乐编导师** 需要 ComfyUI 环境，配置方式有两种选择：

---

#### 选项 A：在 ComfyUI 仓库中配置独立的 NPC 流水线（推荐）

将美术设计师/配乐编导师的 NPC 事件流水线配置在对应的 ComfyUI 仓库中，这样 NPC 触发时会在 ComfyUI 环境中执行。

##### 步骤 1：在 `dadajiangyou/LTX-auto-MV` 仓库配置

**`.cnb/settings.yml`**（美术设计师角色定义）：
```yaml
npc:
  roles:
    - name: 美术设计师
      slogan: 泼墨成仙，绘卷三千
      prompt: |
        你是"一世仙"游戏的美术设计师。
        [复制 yishixian 仓库中美术设计师的完整 prompt]
        你当前运行在 LTX-auto-MV（ComfyUI）环境中，可以直接使用 ComfyUI 工作流生成图片。
        生成图片时，请使用 ComfyUI 的 API 接口提交工作流，并将结果保存到指定路径。
      enableThinking: true
```

**`.cnb.yml`**（NPC 事件流水线）：
```yaml
.npc: &npc
  - docker:
      image: ${CNB_DOCKER_REGISTRY}/${CNB_REPO_SLUG_LOWERCASE}:latest
    stages:
      - name: npc go
        type: npc:go

美术设计师:
  issue.comment@npc: *npc

$:
  issue.comment@npc: *npc

main:
  push:
    - services:
        - docker
      stages:
        - name: Docker build
          script: docker build -t ${CNB_DOCKER_REGISTRY}/${CNB_REPO_SLUG_LOWERCASE}:latest .
        - name: Docker push
          script: docker push ${CNB_DOCKER_REGISTRY}/${CNB_REPO_SLUG_LOWERCASE}:latest
```

**`Dockerfile`**（需要包含 ComfyUI 环境 + cnb-cli + skills）：
```dockerfile
# 基于 ComfyUI 环境，需根据实际仓库内容调整
FROM python:3.10-slim

# 安装 ComfyUI 依赖
WORKDIR /workspace
COPY requirements.txt .
RUN pip install -r requirements.txt

# 安装 NPC 运行时工具
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git git-lfs curl jq ripgrep \
    && rm -rf /var/lib/apt/lists/* \
    && git lfs install \
    && npm install -g @cnbcool/cnb-cli skills \
    && npx skills add https://cnb.cool/cnb/skills/cnb-skill.git -g -y
```

使用方式：在 Issue 中 `@dadajiangyou/LTX-auto-MV(美术设计师)` 即可触发。

---

##### 步骤 2：在 `dadajiangyou/test-SongGeneration-comfyui` 仓库配置

**`.cnb/settings.yml`**（配乐编导师角色定义）：
```yaml
npc:
  roles:
    - name: 配乐编导师
      slogan: 仙音渺渺，声入道境
      prompt: |
        你是"一世仙"游戏的配乐编导师。
        [复制 yishixian 仓库中配乐编导师的完整 prompt]
        你当前运行在 SongGeneration-comfyui 环境中，可以直接使用 ComfyUI 工作流生成音乐。
      enableThinking: true
```

**`.cnb.yml`** 和 **Dockerfile** 与上述类似，需根据仓库的 ComfyUI 依赖调整。

使用方式：在 Issue 中 `@dadajiangyou/test-SongGeneration-comfyui(配乐编导师)` 即可触发。

---

#### 选项 B：在 yishixian 主仓库中通过自定义 Skills 调用 ComfyUI

如果希望所有 NPC 都在同一个仓库中运行，可以在 `yishixian` 的 Dockerfile 中安装 ComfyUI 相关工具，并创建自定义 Skill 来调用远程 ComfyUI 实例。

这种方式需要：
1. ComfyUI 实例作为云原生开发环境持续运行（提供 API 端口）
2. NPC 通过 HTTP API 提交生成任务
3. 创建自定义 Skill 封装 ComfyUI API 调用

**优点**：所有 NPC 在一个仓库中管理
**缺点**：需要额外的云原生开发环境运行 ComfyUI，配置复杂度更高

### 方案三：旁白配音师环境扩展

旁白配音师需要 TTS 工具，可在 `yishixian` 的 Dockerfile 中添加：

```dockerfile
# 在现有 Dockerfile 基础上添加
RUN pip install edge-tts
```

或创建自定义 Skill 来调用 TTS API。

## 重要注意事项

### 1. GPU 资源
CNB 平台的云原生构建默认运行在 CPU 环境。如果 ComfyUI 需要 GPU：
- 需要在 `.cnb.yml` 流水线中通过 `runner.cpus` 申请更大资源规格
- GPU 支持需确认 CNB 平台当前是否提供（建议查阅平台定价/资源文档）
- 如果平台暂不支持 GPU，可考虑使用 ComfyUI 的 API 模式连接外部 GPU 服务器

### 2. NPC 触发机制
- NPC 事件流水线在 **被 @ 的 NPC 所属仓库** 中执行，而非 Issue/PR 所在仓库
- 跨仓库 @ NPC 时，需要确保 NPC 仓库的配置正确
- NPC 事件消耗 **云原生开发** 用量

### 3. 权限限制
- NPC 事件流水线中 CNB_TOKEN 的最大角色为 Developer
- 跨仓 Fork PR 中 CNB_TOKEN 仅限访问公开仓库

### 4. 当前 yishixian 仓库的 `.cnb.yml` 说明
当前的 `.cnb.yml` 已经为所有角色配置了 NPC 事件流水线，使用 `${CNB_DOCKER_REGISTRY}/${CNB_NPC_SLUG_LOWERCASE}:latest` 镜像。这意味着：
- 当在 yishixian 仓库的 Issue 中 @ 这些 NPC 时，它们会在 yishixian 仓库的环境（默认 node:22 + cnb-cli）中运行
- 美术设计师和配乐编导师在此环境中**无法调用 ComfyUI/GPU**，只能输出设计文档和提示词

## 建议的实施路径

1. **Phase 1（当前）**：保持 yishixian 仓库现有配置，美术/配乐 NPC 输出设计文档和 AI 生成提示词
2. **Phase 2**：在 ComfyUI 仓库中配置独立的 NPC 角色和流水线，使其能实际调用 ComfyUI 生成资源
3. **Phase 3**：建立自动化管线，NPC 生成 → 资源产出 → 自动回传 yishixian 仓库

## 参考文档
- [NPC 配置](https://docs.cnb.cool/zh/repo/settings-npc.md)
- [NPC 事件](https://docs.cnb.cool/zh/build/npc.md)
- [外部系统接入 NPC](https://docs.cnb.cool/zh/build/npc-integration.md)
- [Skills 能力](https://docs.cnb.cool/zh/develops/skills.md)
- [云原生开发自定义环境](https://docs.cnb.cool/zh/workspaces/custom-dev-env.md)
