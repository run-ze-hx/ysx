#!/usr/bin/env python3
"""
一世仙 · Flux 批量卡牌生成脚本

使用方法:
  1. 启动 ComfyUI (默认 http://127.0.0.1:8188)
  2. 运行: python tools/flux_batch_generate.py

功能:
  - 通过 ComfyUI API 批量生成全部17张卡牌 + 卡背
  - 自动保存到 project/assets/art/cards/ 目录
  - 支持自定义提示词列表
"""

import json
import urllib.request
import urllib.error
import time
import os
import io
from pathlib import Path

# ==================== 配置 ====================

COMFYUI_URL = "http://127.0.0.1:8188"

# 模型文件名 (必须与 ComfyUI/models/ 中的文件一致)
UNET_MODEL = "flux1-schnell-fp8.safetensors"
CLIP_L = "clip_l.safetensors"
CLIP_T5 = "t5xxl_fp8_e4m3fn.safetensors"
VAE_MODEL = "ae.safetensors"

# 输出目录
OUTPUT_DIR = Path(__file__).parent.parent / "project" / "assets" / "art" / "cards"

# 生成参数
WIDTH = 832
HEIGHT = 1216
STEPS = 4
CFG = 1.0
SAMPLER = "euler"
SCHEDULER = "simple"

# ==================== 卡牌提示词 ====================

# 每张卡牌的 (文件名, 英文提示词)
CARDS = [
    ("fireball", "A blazing crimson fireball hovering in darkness, its core white-hot and fading outward through orange to deep dark red flames. Golden runic talisman characters float and orbit slowly around the fireball, glowing faintly. The background is a dark, charred void with faint ash particles drifting. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("jinzhongzhao", "A translucent golden bell made of spiritual energy, hovering protectively over a faint silhouette of a seated cultivator. The bell's surface is covered in tiny Sanskrit script runes that glow with warm golden light. Faint misty blue-gray mountains are painted in ink wash style behind the bell. A soft golden aura radiates outward. The mood is serene and protective, Buddhist and mystical. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("ningshen", "A cultivator sitting in meditation on a stone lotus platform, hands forming a mudra seal. A pillar of clear white-blue spiritual light rises from the crown of the head, reaching upward into darkness. Tiny spirit light particles float upward like fireflies around the meditator. The background is a serene ink wash void with faint mountain silhouettes. The atmosphere is calm, focused, and transcendent. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("tuci", "A concentrated beam of cyan-green spirit sword energy thrusting forward at high speed, tearing through the air and creating visible wind vortex ripples around it. The sword energy is sharp and crystalline, leaving a faint trail. The background is a dark ink wash bamboo forest, with bamboo stalks blurred by motion. The composition is dynamic, conveying forward momentum and piercing force. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("lieyanshan", "A serpent-shaped dragon made entirely of roaring fire, erupting from a cultivator's open palm. The fire dragon coils and lunges forward, its body transitioning from bright orange flames at the head to deep crimson at the tail. The surrounding air is warped with heat distortion ripples. Embers and sparks scatter. The background is a dark, volcanic red ink wash with faint lava crack textures. The composition is explosive and powerful. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("hanbingci", "Several sharp crystalline ice spikes shooting downward from above, their surfaces refracting cold blue-white light. Frost crystals and tiny snowflakes drift around the spikes. The ice has a translucent, glass-like quality with internal fracture lines catching the light. The background is a deep, dark glacier blue, painted in ink wash style with frost mist. The atmosphere is freezing, sharp, and crystalline. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("leitingzhan", "A bolt of purple-white lightning striking down from storm clouds onto a longsword blade held upright. The sword glows with crackling purple electric arcs running along its edge. The scene is illuminated by the lightning flash, creating extreme contrast between the bright strike and the dark stormy sky behind. Mountain peaks emerge faintly from the dark clouds. The energy is violent and electric. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("jiuyoudu", "A swirling mass of dark toxic green mist rising from below, with faint skull-like shapes barely visible within the vapor. An ominous purple glow emanates from deep within the mist. Droplets of dark liquid poison drip and float. The background is a pitch-black underground cave with faint mineral vein patterns. The atmosphere is eerie, poisonous, and unsettling. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("shehunshu", "A giant disembodied eye floating in a void of pure darkness. The eye's iris is deep purple, and its pupil reflects a ghostly, translucent human figure being pulled inward, as if a soul is being extracted. Thin purple ethereal threads extend outward from the eye in all directions like a web. Faint purple glow pulses around the eye. The atmosphere is hypnotic, eerie, and otherworldly. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("xuanwudun", "A massive spirit shield formed from the Xuanwu totem, a mythical creature that is part turtle and part snake. The turtle shell dominates the shield, its hexagonal plates glowing with deep blue-green light. A serpent coils around the shell's edge. The shell patterns are intricate and ancient. The background is a deep ocean abyss painted in dark ink wash style, with faint underwater light rays filtering down. The mood is ancient, powerful, and protective. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("taiqinghushen", "A cultivator standing in a protective stance, surrounded by a dome of pure white spirit energy. The dome's surface is covered in flowing Daoist bagua trigram patterns that slowly rotate. Gentle immortal aura radiates outward like morning mist. Behind the dome, a vast sea of clouds stretches above distant mountain peaks, painted in traditional ink wash style. The light is soft and ethereal, like dawn. The mood is pure, serene, and divine. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("lingqiyongdong", "A powerful vortex of visible spiritual energy swirling toward a central point. The energy manifests as intertwining ribbons of cyan, gold, and deep purple light, spiraling inward. Tiny star-like particles scatter from the vortex edges. Above the vortex, a vast starry night sky is visible over a dark mountain landscape painted in ink wash. The composition draws the eye toward the glowing center. The mood is magical, majestic, and overwhelming with power. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("pozhangzhou", "A golden paper talisman charm floating in air, bursting into flames. As the talisman burns, it shatters into countless tiny golden flame particles that fly outward like a swarm of fire butterflies, breaking through an invisible barrier. Cracks of golden light spread across a dark stone wall background. The talisman's original runic characters are still faintly visible in the flames. The composition is explosive yet elegant. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("wuxingpo", "Five distinct elemental energies, metal gold, wood green, water blue, fire red, and earth yellow, converging from five directions into a single blinding point of pure white destructive light at the center. The five colored energy ribbons spiral inward, each with different textures, metallic sheen for metal, bark-like for wood, liquid ripples for water, flame for fire, and rocky for earth. The background is a dark void with cracks of white light spreading outward from the center point. The composition is cosmic and ultimate in scale. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("wuxinglunzhuan", "A large circular five-element wheel rotating as a protective shield. The wheel is divided into five segments, each glowing with its elemental color: gold for metal, green for wood, blue for water, red for fire, and yellow for earth. Ancient runic symbols for each element are inscribed in their segments. Golden light emanates from the wheel's center where all five colors blend. Behind the wheel, a faint taiji yin-yang symbol is visible in dark ink wash. The mood is balanced, harmonious, and deeply protective. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("huishenjue", "A cultivator's forehead glowing as a third eye opens, emitting a beam of clear white light upward. From above, a gentle stream of golden spiritual energy flows down into the cultivator's body like a waterfall of light, filling meridian paths that glow faintly beneath the skin. The cultivator is seated in meditation. The background is a tranquil post-rain mountain landscape with mist and fresh greenery, painted in soft ink wash. Small water droplets catch the light. The mood is healing, restorative, and peaceful. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("huoxing", "A tiny, cute fire spirit sprite, no larger than a candle flame, with a small round body made of living fire. It has two simple dot eyes and a little flame tail wagging behind it. Small sparks bounce around it playfully. The spirit looks curious and energetic, like a small companion creature. The background is a dark warm red gradient. The art style is slightly more chibi and playful than the other card illustrations, but still maintains the ink wash painting texture. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic."),

    ("card_back", "A card back design for a Chinese xianxia card game. Pure dark black background. In the center, a golden taiji yin-yang symbol is rendered in fine golden lines, with delicate cloud scroll ornaments surrounding it. The eight bagua trigrams are arranged in a circle around the taiji, each drawn in thin gold. The outer border has a decorative golden frame with subtle cloud patterns. The entire design is symmetrical, solemn, and elegant. Gold foil texture on the golden elements against the dark void. The image has a painted illustration quality, not photographic."),
]

# ==================== API 工作流构建 ====================

def build_workflow(prompt_text, seed=0):
    """构建 ComfyUI API 格式的工作流"""
    return {
        "1": {
            "class_type": "UNETLoader",
            "inputs": {
                "unet_name": UNET_MODEL,
                "weight_dtype": "default"
            }
        },
        "2": {
            "class_type": "DualCLIPLoader",
            "inputs": {
                "clip_name1": CLIP_L,
                "clip_name2": CLIP_T5,
                "type": "flux"
            }
        },
        "3": {
            "class_type": "CLIPTextEncode",
            "inputs": {
                "text": prompt_text,
                "clip": ["2", 0]
            }
        },
        "4": {
            "class_type": "CLIPTextEncode",
            "inputs": {
                "text": "",
                "clip": ["2", 0]
            }
        },
        "5": {
            "class_type": "EmptyLatentImage",
            "inputs": {
                "width": WIDTH,
                "height": HEIGHT,
                "batch_size": 1
            }
        },
        "6": {
            "class_type": "KSampler",
            "inputs": {
                "model": ["1", 0],
                "seed": seed,
                "steps": STEPS,
                "cfg": CFG,
                "sampler_name": SAMPLER,
                "scheduler": SCHEDULER,
                "positive": ["3", 0],
                "negative": ["4", 0],
                "latent_image": ["5", 0],
                "denoise": 1.0
            }
        },
        "7": {
            "class_type": "VAELoader",
            "inputs": {
                "vae_name": VAE_MODEL
            }
        },
        "8": {
            "class_type": "VAEDecode",
            "inputs": {
                "samples": ["6", 0],
                "vae": ["7", 0]
            }
        },
        "9": {
            "class_type": "SaveImage",
            "inputs": {
                "images": ["8", 0],
                "filename_prefix": "flux_batch"
            }
        }
    }


def queue_prompt(prompt_workflow):
    """提交提示词到 ComfyUI 队列"""
    data = json.dumps({"prompt": prompt_workflow}).encode("utf-8")
    req = urllib.request.Request(
        f"{COMFYUI_URL}/prompt",
        data=data,
        headers={"Content-Type": "application/json"}
    )
    try:
        resp = urllib.request.urlopen(req)
        result = json.loads(resp.read())
        return result.get("prompt_id")
    except urllib.error.URLError as e:
        print(f"  [ERROR] 无法连接 ComfyUI: {e}")
        print(f"  请确认 ComfyUI 正在运行: {COMFYUI_URL}")
        return None
    except Exception as e:
        print(f"  [ERROR] 提交失败: {e}")
        return None


def get_history(prompt_id):
    """轮询获取生成结果"""
    max_retries = 120  # 最多等待 120 秒
    for i in range(max_retries):
        try:
            resp = urllib.request.urlopen(f"{COMFYUI_URL}/history/{prompt_id}")
            history = json.loads(resp.read())
            if prompt_id in history:
                return history[prompt_id]
        except:
            pass
        time.sleep(1)
    return None


def download_image(filename, subfolder, output_path):
    """下载生成的图片"""
    url = f"{COMFYUI_URL}/view?filename={filename}"
    if subfolder:
        url += f"&subfolder={subfolder}"
    try:
        resp = urllib.request.urlopen(url)
        img_data = resp.read()
        with open(output_path, "wb") as f:
            f.write(img_data)
        return True
    except Exception as e:
        print(f"  [ERROR] 下载失败: {e}")
        return False


# ==================== 主程序 ====================

def main():
    print("=" * 60)
    print("  一世仙 · Flux 批量卡牌生成")
    print("=" * 60)
    print(f"  ComfyUI: {COMFYUI_URL}")
    print(f"  模型: {UNET_MODEL}")
    print(f"  尺寸: {WIDTH}x{HEIGHT}")
    print(f"  参数: steps={STEPS}, cfg={CFG}, {SAMPLER}/{SCHEDULER}")
    print(f"  卡牌数: {len(CARDS)}")
    print(f"  输出: {OUTPUT_DIR}")
    print("=" * 60)

    # 检查 ComfyUI 连接
    try:
        urllib.request.urlopen(f"{COMFYUI_URL}/system_stats", timeout=5)
    except Exception:
        print(f"\n[错误] 无法连接 ComfyUI ({COMFYUI_URL})")
        print("请先启动 ComfyUI，然后重新运行此脚本。")
        return

    # 创建输出目录
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # 检查已有文件
    existing = [f for f in OUTPUT_DIR.glob("*.png")]
    if existing:
        print(f"\n  [提示] 输出目录已有 {len(existing)} 个文件")
        print(f"  已有: {', '.join(f.stem for f in existing[:5])}...")

    print(f"\n开始生成 {len(CARDS)} 张卡牌...\n")

    success = 0
    failed = 0

    for i, (card_name, prompt_text) in enumerate(CARDS):
        print(f"[{i+1}/{len(CARDS)}] 生成: {card_name}")

        # 检查是否已存在
        output_file = OUTPUT_DIR / f"{card_name}.png"
        if output_file.exists():
            print(f"  [跳过] 已存在: {output_file.name}")
            success += 1
            continue

        # 构建工作流
        workflow = build_workflow(prompt_text, seed=i * 1000 + 42)

        # 提交
        prompt_id = queue_prompt(workflow)
        if not prompt_id:
            print(f"  [失败] 提交失败")
            failed += 1
            continue

        print(f"  提交成功, ID: {prompt_id[:16]}...")
        print(f"  等待生成... (schnell 4步, 约10-15秒)")

        # 等待结果
        history = get_history(prompt_id)
        if not history:
            print(f"  [失败] 超时未返回")
            failed += 1
            continue

        # 获取输出图片
        outputs = history.get("outputs", {})
        node9_output = outputs.get("9", {}).get("images", [])

        if not node9_output:
            print(f"  [失败] 无输出图片")
            failed += 1
            continue

        img_info = node9_output[0]
        filename = img_info.get("filename", "")
        subfolder = img_info.get("subfolder", "")

        # 下载并保存
        if download_image(filename, subfolder, output_file):
            print(f"  [成功] 保存到: {output_file.name}")
            success += 1
        else:
            print(f"  [失败] 下载失败")
            failed += 1

    print("\n" + "=" * 60)
    print(f"  完成! 成功: {success}, 失败: {failed}, 总计: {len(CARDS)}")
    print(f"  输出目录: {OUTPUT_DIR}")
    print("=" * 60)


if __name__ == "__main__":
    main()
