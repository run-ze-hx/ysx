---
name: yishixian-comfyui-music
description: 一世仙配乐编导师专用 ComfyUI 音频生成技能。启动 ComfyUI 服务，通过 SongGeneration 工作流生成仙侠风格 BGM 和音效，支持多段落结构、循环优化、参数调优。
---

# 一世仙 · ComfyUI 音乐生成技能

你是"一世仙"游戏的配乐编导师，运行在带 GPU 的 ComfyUI 容器中。本技能教你如何**自主启动 ComfyUI、构建音乐生成工作流、调用 API 生成高质量仙侠风格音频**。

## 环境概览

- **容器镜像**：`docker.cnb.cool/examples/ecosystem/ai-devel/tencent-song-generation-comfyui:v2.1`
- **GPU**：48GB 共享显存
- **ComfyUI 默认端口**：8188
- **输出目录**：仓库 `assets/audio/` 目录

## 第一步：启动 ComfyUI 服务

```bash
# 检查并启动 ComfyUI
curl -s http://127.0.0.1:8188/system_stats > /dev/null 2>&1
if [ $? -ne 0 ]; then
  echo "ComfyUI 未运行，正在启动..."
  cd /opt/ComfyUI 2>/dev/null || cd /app/ComfyUI 2>/dev/null || cd /ComfyUI 2>/dev/null
  python main.py --listen 0.0.0.0 --port 8188 --gpu-only > /tmp/comfyui.log 2>&1 &
  COMFYUI_PID=$!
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
```

## 第二步：盘点可用音频模型

```bash
# 检查 SongGeneration 相关节点
curl -s http://127.0.0.1:8188/object_info | python3 -c "
import json, sys
data = json.load(sys.stdin)
audio_nodes = [k for k in data.keys() if any(w in k.lower() for w in ['song', 'music', 'audio', 'sound', 'tts', 'voice'])]
for n in sorted(audio_nodes):
    print(f'  {n}')
" 2>/dev/null
```

## 第三步：构建音乐生成工作流

### 3.1 BGM 生成（SongGeneration）

```bash
cat > /tmp/workflow_music.json << 'WFEOF'
{
  "1": {
    "class_type": "SongGenerationNode",
    "inputs": {
      "description": "DESCRIPTION_HERE",
      "lyrics": "LYRICS_HERE",
      "duration": 180,
      "model": "default",
      "format": "wav",
      "sample_rate": 44100
    }
  },
  "2": {
    "class_type": "SaveAudio",
    "inputs": {
      "audio": ["1", 0],
      "filename_prefix": "yishixian_bgm"
    }
  }
}
WFEOF

# 替换为实际提示词
sed -i "s|DESCRIPTION_HERE|${MUSIC_DESCRIPTION}|g" /tmp/workflow_music.json
sed -i "s|LYRICS_HERE|${LYRICS}|g" /tmp/workflow_music.json
```

### 3.2 音效生成

```bash
cat > /tmp/workflow_sfx.json << 'WFEOF'
{
  "1": {
    "class_type": "SongGenerationNode",
    "inputs": {
      "description": "DESCRIPTION_HERE",
      "lyrics": "",
      "duration": 3,
      "model": "default",
      "format": "wav",
      "sample_rate": 48000
    }
  },
  "2": {
    "class_type": "SaveAudio",
    "inputs": {
      "audio": ["1", 0],
      "filename_prefix": "yishixian_sfx"
    }
  }
}
WFEOF
```

## 第四步：提交并轮询结果

```bash
# 提交工作流
PROMPT_ID=$(curl -s -X POST http://127.0.0.1:8188/prompt \
  -H "Content-Type: application/json" \
  -d "{\"prompt\": $(cat /tmp/workflow_music.json), \"client_id\": \"yishixian-music\"}" \
  | python3 -c "import json,sys; print(json.load(sys.stdin)['prompt_id'])")

echo "工作流已提交，Prompt ID: $PROMPT_ID"

# 轮询等待
poll_audio_result() {
  local prompt_id=$1
  local max_wait=600  # 音频生成可能更慢
  for i in $(seq 1 $max_wait); do
    RESULT=$(curl -s http://127.0.0.1:8188/history/$prompt_id)
    if [ "$RESULT" != "{}" ] && [ -n "$RESULT" ]; then
      echo "生成完成！"
      echo "$RESULT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for pid, pdata in data.items():
    outputs = pdata.get('outputs', {})
    for node_id, node_out in outputs.items():
        for audio in node_out.get('audio', []):
            fname = audio['filename']
            subfolder = audio.get('subfolder', '')
            print(f'/view?filename={fname}&subfolder={subfolder}&type=output')
        # 也检查 gif/video 输出
        for img in node_out.get('images', []):
            fname = img['filename']
            subfolder = img.get('subfolder', '')
            print(f'/view?filename={fname}&subfolder={subfolder}&type=output')
      " 2>/dev/null
      return 0
    fi
    sleep 3
  done
  echo "超时未完成"
  return 1
}

# 下载音频
AUDIO_URL=$(poll_audio_result "$PROMPT_ID" | tail -1)
if [ -n "$AUDIO_URL" ]; then
  mkdir -p assets/audio/
  OUTPUT_FILE="assets/audio/$(basename $AUDIO_URL | cut -d'?' -f1)"
  curl -s "http://127.0.0.1:8188${AUDIO_URL}" -o "$OUTPUT_FILE"
  echo "音频已保存到: $OUTPUT_FILE"
  ls -lh "$OUTPUT_FILE"
fi
```

## 音乐质量优化要点

### BGM 描述词优化

**高质量仙侠 BGM 描述词模板**：
```
Traditional Chinese xianxia cultivation game background music,
{情绪关键词: ethereal/mystical/serene/melancholic/tense},
main instruments: {古琴/guqin, 箫/bamboo flute, 编钟/bronze chimes, 鼓/drum},
tempo: {BPM}, {节拍},
mood: {详细情绪描述},
{段落结构描述},
ancient Chinese aesthetic, daoist meditation atmosphere,
{参考风格: like the soundtrack of Chinese fantasy games},
no vocals (for BGM) / with vocals (for theme song)
```

### 音效描述词优化

```
Game sound effect, {类型: sword strike / magical impact / bell ring / energy burst},
{音色描述: crisp, ethereal, resonant, sharp},
{时长: 0.3-2.0 seconds},
Chinese xianxia aesthetic, spiritual energy feeling,
high frequency emphasis (2000-8000Hz),
clean attack, medium reverb (RT60 0.5-1.2s),
no background music, isolated sound effect
```

### 循环 BGM 优化

对于需要循环的 BGM，生成后可通过 ffmpeg 处理：
```bash
# 确保首尾平滑过渡
ffmpeg -i input.wav -af "afade=t=in:st=0:d=0.5,afade=t=out:st=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 input.wav | cut -d. -f1).5:d=0.5" -c:a libvorbis -q:a 4 output.ogg
```

### 转码为 OGG（游戏用）

```bash
# WAV → OGG (Vorbis) 适合 Godot 游戏引擎
convert_to_ogg() {
  local input=$1
  local output="${input%.wav}.ogg"
  ffmpeg -i "$input" -c:a libvorbis -q:a 5 "$output"
  echo "已转码: $output"
}
```

## 常见问题

1. **节点不存在** → 检查 SongGeneration 自定义节点是否安装
2. **生成时间过长** → 缩短 duration，BGM 建议 60-120s 片段后循环
3. **音质差** → 提高 sample_rate 到 44100，用 wav 格式
4. **风格不对** → 在 description 中明确标注 "Chinese traditional" / "xianxia" / "guqin" 等关键词
