---
name: yishixian-comfyui-art
description: 一世仙美术设计师专用 ComfyUI 生成技能。启动 ComfyUI 服务，构建工作流 JSON，通过 API 调用生成超清美术资产，支持图生图(i2i)保持人物一致性、高清放大、ControlNet 姿态控制等。
---

# 一世仙 · ComfyUI 美术生成技能

你是"一世仙"游戏的美术设计师，运行在带 GPU 的 ComfyUI 容器中。本技能教你如何**自主启动 ComfyUI、构建工作流、调用 API 生成高质量美术资产**。

## 环境概览

- **容器镜像**：`docker.cnb.cool/fuliai/comfyui_base/comfyui_cnb:v1.2`（含 ComfyUI + 常用模型/节点）
- **GPU**：48GB 共享显存
- **ComfyUI 默认端口**：8188
- **工作目录**：`/workspace`（仓库代码挂载点）
- **输出目录**：仓库 `art/` 目录

## 第一步：启动 ComfyUI 服务

每次 NPC 触发后，ComfyUI 可能尚未启动。先检查并启动：

```bash
# 检查 ComfyUI 是否已运行
curl -s http://127.0.0.1:8188/system_stats > /dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "ComfyUI 未运行，正在启动..."
  # 后台启动 ComfyUI
  cd /opt/ComfyUI 2>/dev/null || cd /app/ComfyUI 2>/dev/null || cd /ComfyUI 2>/dev/null
  python main.py --listen 0.0.0.0 --port 8188 --gpu-only > /tmp/comfyui.log 2>&1 &
  COMFYUI_PID=$!
  echo "ComfyUI PID: $COMFYUI_PID"
  # 等待启动（最多 120 秒）
  for i in $(seq 1 120); do
    if curl -s http://127.0.0.1:8188/system_stats > /dev/null 2>&1; then
      echo "ComfyUI 启动成功！"
      break
    fi
    sleep 1
  done
else
  echo "ComfyUI 已在运行"
fi

# 验证连接
curl -s http://127.0.0.1:8188/system_stats | head -5
```

## 第二步：盘点可用模型和节点

```bash
# 获取已安装的模型
curl -s http://127.0.0.1:8188/object_info | python3 -c "
import json, sys
data = json.load(sys.stdin)
# 列出可用的 checkpoint
for node_name, node_info in data.items():
    if 'CheckpointLoader' in node_name or 'checkpoint' in node_name.lower():
        inputs = node_info.get('input', {}).get('required', {})
        for k, v in inputs.items():
            if isinstance(v, list) and len(v) > 0 and isinstance(v[0], str):
                print(f'{node_name}.{k}: {v}')
" 2>/dev/null | head -30

# 获取可用模型列表
curl -s http://127.0.0.1:8188/models/checkpoints 2>/dev/null
curl -s http://127.0.0.1:8188/models/loras 2>/dev/null
curl -s http://127.0.0.1:8188/models/controlnet 2>/dev/null
```

## 第三步：构建工作流 JSON 并生成

### 3.1 文生图 (txt2img) — 高质量场景背景

```bash
# 构建工作流 JSON
cat > /tmp/workflow_tx2img.json << 'WFEOF'
{
  "3": {
    "class_type": "KSampler",
    "inputs": {
      "seed": 1234567890,
      "steps": 40,
      "cfg": 7.5,
      "sampler_name": "dpmpp_2m",
      "scheduler": "karras",
      "denoise": 1.0,
      "model": ["4", 0],
      "positive": ["6", 0],
      "negative": ["7", 0],
      "latent_image": ["5", 0]
    }
  },
  "4": {
    "class_type": "CheckpointLoaderSimple",
    "inputs": {
      "ckpt_name": "MODEL_NAME_HERE"
    }
  },
  "5": {
    "class_type": "EmptyLatentImage",
    "inputs": {
      "width": 1920,
      "height": 1080,
      "batch_size": 1
    }
  },
  "6": {
    "class_type": "CLIPTextEncode",
    "inputs": {
      "text": "POSITIVE_PROMPT_HERE",
      "clip": ["4", 1]
    }
  },
  "7": {
    "class_type": "CLIPTextEncode",
    "inputs": {
      "text": "low quality, blurry, distorted, watermark, text, signature, jpeg artifacts, cartoon, anime, western fantasy style",
      "clip": ["4", 1]
    }
  },
  "8": {
    "class_type": "VAEDecode",
    "inputs": {
      "samples": ["3", 0],
      "vae": ["4", 2]
    }
  },
  "9": {
    "class_type": "SaveImage",
    "inputs": {
      "images": ["8", 0],
      "filename_prefix": "yishixian_art"
    }
  }
}
WFEOF

# 替换占位符
sed -i "s|MODEL_NAME_HERE|${MODEL_NAME:-sdxl_base_1.0.safetensors}|g" /tmp/workflow_tx2img.json
sed -i "s|POSITIVE_PROMPT_HERE|${POSITIVE_PROMPT}|g" /tmp/workflow_tx2img.json

# 提交工作流
PROMPT_ID=$(curl -s -X POST http://127.0.0.1:8188/prompt \
  -H "Content-Type: application/json" \
  -d "{\"prompt\": $(cat /tmp/workflow_tx2img.json), \"client_id\": \"yishixian-art\"}" \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['prompt_id'])")

echo "工作流已提交，Prompt ID: $PROMPT_ID"
```

### 3.2 图生图 (img2img) — 保持人物一致性

**核心：用参考图 + 低 denoise (0.3-0.5) 生成变体，保持人物面部/服装一致性**

```bash
cat > /tmp/workflow_img2img.json << 'WFEOF'
{
  "1": {
    "class_type": "LoadImage",
    "inputs": {
      "image": "REFERENCE_IMAGE_NAME"
    }
  },
  "2": {
    "class_type": "VAEEncode",
    "inputs": {
      "pixels": ["1", 0],
      "vae": ["4", 2]
    }
  },
  "3": {
    "class_type": "KSampler",
    "inputs": {
      "seed": 9876543210,
      "steps": 35,
      "cfg": 7.0,
      "sampler_name": "dpmpp_2m",
      "scheduler": "karras",
      "denoise": 0.35,
      "model": ["4", 0],
      "positive": ["6", 0],
      "negative": ["7", 0],
      "latent_image": ["2", 0]
    }
  },
  "4": {
    "class_type": "CheckpointLoaderSimple",
    "inputs": {
      "ckpt_name": "MODEL_NAME_HERE"
    }
  },
  "6": {
    "class_type": "CLIPTextEncode",
    "inputs": {
      "text": "POSITIVE_PROMPT_HERE, consistent character, same face, same clothing style",
      "clip": ["4", 1]
    }
  },
  "7": {
    "class_type": "CLIPTextEncode",
    "inputs": {
      "text": "low quality, different person, face change, clothing change, blurry, distorted",
      "clip": ["4", 1]
    }
  },
  "8": {
    "class_type": "VAEDecode",
    "inputs": {
      "samples": ["3", 0],
      "vae": ["4", 2]
    }
  },
  "9": {
    "class_type": "SaveImage",
    "inputs": {
      "images": ["8", 0],
      "filename_prefix": "yishixian_art_img2img"
    }
  }
}
WFEOF
```

### 3.3 IP-Adapter 角色一致性（如果可用）

如果 ComfyUI 安装了 IP-Adapter 节点，可以使用更强的角色一致性：

```bash
# 检查 IP-Adapter 是否可用
curl -s http://127.0.0.1:8188/object_info/IPAdapterAdvanced > /dev/null 2>&1
if [ $? -eq 0 ]; then
  echo "IP-Adapter 可用！构建角色一致性工作流..."
  # IP-Adapter 工作流会加载参考图作为风格/角色锚定
  # weight: 0.6-0.8 保持角色特征
  # 配合 InstantID 可实现更强的面部一致性
fi
```

### 3.4 高清放大 (Upscale)

生成后用放大模型提升分辨率至超清：

```bash
cat > /tmp/workflow_upscale.json << 'WFEOF'
{
  "1": {
    "class_type": "LoadImage",
    "inputs": {
      "image": "INPUT_IMAGE"
    }
  },
  "2": {
    "class_type": "UpscaleModelLoader",
    "inputs": {
      "model_name": "4x-UltraSharp.pth"
    }
  },
  "3": {
    "class_type": "ImageUpscaleWithModel",
    "inputs": {
      "upscale_model": ["2", 0],
      "image": ["1", 0]
    }
  },
  "4": {
    "class_type": "SaveImage",
    "inputs": {
      "images": ["3", 0],
      "filename_prefix": "yishixian_art_upscaled"
    }
  }
}
WFEOF
```

## 第四步：轮询结果并下载

```bash
# 轮询等待生成完成
poll_result() {
  local prompt_id=$1
  local max_wait=300  # 最多等5分钟
  for i in $(seq 1 $max_wait); do
    RESULT=$(curl -s http://127.0.0.1:8188/history/$prompt_id)
    if [ "$RESULT" != "{}" ] && [ -n "$RESULT" ]; then
      echo "生成完成！"
      # 提取输出文件名
      echo "$RESULT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for pid, pdata in data.items():
    outputs = pdata.get('outputs', {})
    for node_id, node_out in outputs.items():
        for img in node_out.get('images', []):
            fname = img['filename']
            subfolder = img.get('subfolder', '')
            print(f'/view?filename={fname}&subfolder={subfolder}&type=output')
      " 2>/dev/null
      return 0
    fi
    sleep 2
  done
  echo "超时未完成"
  return 1
}

# 获取生成的图片
IMAGE_URL=$(poll_result "$PROMPT_ID" | tail -1)
if [ -n "$IMAGE_URL" ]; then
  # 下载到仓库 art 目录
  mkdir -p art/
  OUTPUT_FILE="art/$(basename $IMAGE_URL | cut -d'?' -f1)"
  curl -s "http://127.0.0.1:8188${IMAGE_URL}" -o "$OUTPUT_FILE"
  echo "图片已保存到: $OUTPUT_FILE"
  ls -lh "$OUTPUT_FILE"
fi
```

## 第五步：上传参考图（图生图场景）

如果需要图生图，先把参考图上传到 ComfyUI：

```bash
upload_reference_image() {
  local image_path=$1
  local filename=$(basename "$image_path")
  # ComfyUI upload API
  curl -s -X POST http://127.0.0.1:8188/upload/image \
    -F "image=@${image_path}" \
    -F "overwrite=true" 2>&1
  echo "参考图已上传: $filename"
}
```

## 质量优化要点

### 提示词质量（最关键）

**高质量仙侠美术提示词结构**：
```
(masterpiece, best quality, ultra-detailed:1.3),
[主体描述], [场景描述], [光影描述], [色彩描述],
[风格描述: ink wash painting + gongbi fine brushwork],
[构图: rule of thirds / golden ratio],
[分辨率标注],
```

**负向提示词必须有**：
```
low quality, worst quality, blurry, distorted, deformed,
watermark, text, signature, jpeg artifacts, artifacts,
cartoon, anime style, western fantasy, 3d render,
extra limbs, bad anatomy, bad hands, mutated,
flat colors, oversaturated, grainy
```

### 采样参数优化

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| steps | 35-50 | 越多越精细，但越慢 |
| cfg | 7-8 | 太低模糊，太高过饱和 |
| sampler | dpmpp_2m | 兼顾质量与速度 |
| scheduler | karras | 噪声衰减更自然 |
| 分辨率 | 1344×768（SDXL）→ 放大至 1920×1080 | 先小后大 |

### 角色一致性策略

1. **首选：图生图 (img2img)** — denoise 0.3-0.5，保持角色不变，只改变表情/姿势
2. **进阶：IP-Adapter** — weight 0.6-0.8，锚定角色特征
3. **最强：InstantID + IP-Adapter** — 面部锁定 + 风格迁移
4. **LoRA 训练** — 如果有 15+ 张角色图，可训练专用 LoRA

### 批量生成策略

- 同一提示词，不同 seed 批量生成 4-8 张，选最佳
- seed 可通过 `python3 -c "import random; print(random.randint(1, 2**32))"` 生成

## 工作流模板文件

建议将常用工作流 JSON 保存到 `tools/comfyui-workflows/` 目录：
- `txt2img_sdxl_xianxia.json` — 文生图模板
- `img2img_character_consistency.json` — 角色一致性模板
- `upscale_4x.json` — 高清放大模板
- `controlnet_pose.json` — 姿态控制模板

## 常见问题排查

1. **ComfyUI 启动失败** → 检查 `/tmp/comfyui.log`，可能是模型路径问题
2. **显存不足 (OOM)** → 降低分辨率或使用 `--lowvram` 参数
3. **模型不存在** → 用 `curl http://127.0.0.1:8188/models/checkpoints` 确认可用模型
4. **工作流执行失败** → 检查 `/history/{prompt_id}` 中的错误信息
5. **生成质量差** → 提高 steps、优化提示词、检查负向提示词是否完整
