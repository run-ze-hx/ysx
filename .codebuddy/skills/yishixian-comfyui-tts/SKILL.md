---
name: yishixian-comfyui-tts
description: 一世仙旁白配音师专用 TTS 语音生成技能。使用 edge-tts 或 ComfyUI TTS 节点生成仙侠风格角色配音和旁白，支持多角色音色、语速/音调调节、批量生成。
---

# 一世仙 · TTS 语音生成技能

你是"一世仙"游戏的旁白配音师。本技能教你如何**使用 TTS 工具生成高质量仙侠风格配音**。

## 方案一：edge-tts（无需 GPU，推荐 MVP 阶段）

### 安装

```bash
pip install edge-tts 2>/dev/null || pip3 install edge-tts
```

### 生成单条配音

```bash
generate_tts() {
  local text="$1"
  local voice="$2"
  local rate="$3"  # 语速: +0% / -10% / +15%
  local pitch="$4" # 音调: +0Hz / -5Hz / +10Hz
  local output="$5"

  edge-tts \
    --voice "$voice" \
    --text "$text" \
    --rate "$rate" \
    --pitch "$pitch" \
    --write-media "$output" \
    --write-subtitles "${output%.wav}.vtt"

  echo "✅ 配音已生成: $output"
  ls -lh "$output"
}
```

### 角色音色配置

| 角色 | voice | rate | pitch | 说明 |
|------|-------|------|-------|------|
| 旁白(男) | zh-CN-YunxiNeural | -5% | -2Hz | 沉稳说书人 |
| 旁白(女) | zh-CN-XiaoxiaoNeural | -5% | -3Hz | 温婉悠远 |
| 老者 | zh-CN-YunyangNeural | -15% | -8Hz | 苍老慈祥 |
| 年轻修士(男) | zh-CN-YunjianNeural | +0% | +0Hz | 清朗坚毅 |
| 年轻修士(女) | zh-CN-XiaoyiNeural | +0% | +2Hz | 灵动活泼 |
| 反派(男) | zh-CN-YunjianNeural | -10% | -5Hz | 阴冷低沉 |
| 反派(女) | zh-CN-XiaomoNeural | -5% | -3Hz | 冷艳 |
| 系统/天道 | zh-CN-YunfengNeural | -20% | -10Hz | 庄严宏大 |

### 批量生成

```bash
batch_generate() {
  local output_dir="assets/audio/vo"
  mkdir -p "$output_dir"

  # 从配音脚本文件读取并批量生成
  # 格式: 角色名|情绪|语速|音调|台词文本
  while IFS='|' read -r role emotion rate pitch text; do
    voice=$(get_voice_for_role "$role")
    filename="vo_${role}_${emotion}_$(date +%s).wav"
    generate_tts "$text" "$voice" "$rate" "$pitch" "$output_dir/$filename"
  done < voice_script.txt
}
```

### 转码为游戏格式

```bash
# WAV → OGG (Godot 推荐)
convert_vo_ogg() {
  local input=$1
  local output="${input%.wav}.ogg"
  ffmpeg -i "$input" -c:a libvorbis -q:a 5 "$output" 2>/dev/null
  echo "已转码: $output"
}
```

## 方案二：ComfyUI TTS（需要 GPU，高质量）

如果容器中有 ComfyUI 且安装了 TTS 节点：

```bash
# 启动 ComfyUI（同美术技能）
curl -s http://127.0.0.1:8188/system_stats > /dev/null 2>&1 || {
  cd /opt/ComfyUI 2>/dev/null || cd /app/ComfyUI 2>/dev/null
  python main.py --listen 0.0.0.0 --port 8188 --gpu-only > /tmp/comfyui.log 2>&1 &
  for i in $(seq 1 120); do
    curl -s http://127.0.0.1:8188/system_stats > /dev/null 2>&1 && break
    sleep 1
  done
}

# 检查 TTS 节点
curl -s http://127.0.0.1:8188/object_info | python3 -c "
import json, sys
data = json.load(sys.stdin)
tts_nodes = [k for k in data.keys() if any(w in k.lower() for w in ['tts', 'voice', 'speech'])]
for n in sorted(tts_nodes):
    print(f'  {n}')
" 2>/dev/null
```

## 质量优化要点

1. **语速**：仙侠配音比正常语速慢 5-15%，营造悠远感
2. **音调**：老者降低 5-10Hz，年轻角色可微升
3. **停顿**：在句号处自然停顿，edge-tts 会自动处理
4. **批量一致**：同一角色的所有台词用相同的 voice/rate/pitch 参数
5. **后期处理**：可用 ffmpeg 添加轻微混响增强仙侠氛围
   ```bash
   ffmpeg -i input.wav -af "aecho=0.8:0.9:1000|1800:0.3|0.25" output.wav
   ```
