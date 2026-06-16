#!/usr/bin/env python3
"""
一世仙 · 音效合成生成器
使用程序化合成方式生成仙侠风格音效（P0 MVP版本）

技术栈：numpy + scipy + soundfile
规格：WAV, 48kHz, 16bit, 单声道

生成的音效遵循仙侠音效风格锚点：
- 清脆、空灵、有"灵气感"
- 中高频为主（2000-8000Hz）
- 起音干净利落（5-20ms）
- 中等混响（RT60 0.5-1.2s）
- 不使用真实枪声/爆炸/金属碰撞采样
"""

import numpy as np
import soundfile as sf
from scipy.signal import butter, filtfilt
import os

SAMPLE_RATE = 48000
OUTPUT_DIR = "assets/audio/sfx"

# ─── 工具函数 ──────────────────────────────────────────────

def normalize(audio, target_db=-12):
    """归一化到目标响度"""
    rms = np.sqrt(np.mean(audio**2))
    if rms < 1e-10:
        return audio
    return audio * (10 ** (target_db / 20.0) / rms)

def fade_out(audio, fade_samples):
    """尾部淡出"""
    fade = np.linspace(1.0, 0.0, min(fade_samples, len(audio)))
    audio[-len(fade):] *= fade
    return audio

def add_reverb(audio, delays_ms, gains, wet=0.3):
    """简易混响（延迟线 + 反馈）"""
    n = normalize(audio, -6)
    rv = np.zeros_like(n)
    for d, g in zip(delays_ms, gains):
        s = int(d * SAMPLE_RATE / 1000)
        if s < len(n):
            rv[s:] += n[:-s] * g
    rv = normalize(rv, -12)
    return n * (1 - wet) + rv * wet

def place_layer(audio, signal, offset_sec):
    """将信号层放置到指定偏移位置"""
    offset = int(offset_sec * SAMPLE_RATE)
    end = min(offset + len(signal), len(audio))
    actual = end - offset
    if actual > 0:
        audio[offset:end] += signal[:actual]
    return audio

# ─── 封面音效 ──────────────────────────────────────────────

def generate_cover_sword():
    """剑鸣音效 1.5s — 配合LOGO浮现"""
    sr = SAMPLE_RATE
    duration = 1.5
    audio = np.zeros(int(sr * duration))

    # L1: 瞬态攻击 "叮" (0-0.05s)
    transient_len = int(0.05 * sr)
    transient = np.random.randn(transient_len) * np.exp(-np.linspace(0, 20, transient_len))
    b, a = butter(4, 4000 / (sr / 2), btype='high')
    transient = filtfilt(b, a, transient)
    audio = place_layer(audio, transient * 0.6, 0)

    # L2: 金属泛音爬升 (0.02-0.30s)
    rise_len = int(0.28 * sr)
    rise_t = np.linspace(0, 0.28, rise_len)
    rise = (np.sin(2 * np.pi * 2800 * rise_t + 5 * rise_t ** 2) * 0.5 +
            np.sin(2 * np.pi * 4200 * rise_t + 8 * rise_t ** 2) * 0.3 +
            np.sin(2 * np.pi * 5600 * rise_t) * 0.2)
    rise *= np.minimum(rise_t / 0.05, 1.0) * np.exp(-rise_t * 3)
    audio = place_layer(audio, rise * 0.4, 0.02)

    # L3: 主体剑鸣 (0.05-1.05s) — 带vibrato
    hum_len = int(1.0 * sr)
    hum_t = np.linspace(0, 1.0, hum_len)
    vibrato = 1 + 0.003 * np.sin(2 * np.pi * 5.5 * hum_t)
    hum = np.sin(2 * np.pi * np.cumsum(vibrato) * 3200 / sr) * 0.5
    hum += np.sin(2 * np.pi * 3600 * hum_t) * 0.2 + np.sin(2 * np.pi * 4800 * hum_t) * 0.15
    hum *= np.exp(-hum_t * 1.8)
    audio = place_layer(audio, hum * 0.5, 0.05)

    # L4: 气感尾韵 (0.80-1.50s)
    tail_len = int(0.70 * sr)
    tail_t = np.linspace(0, 0.70, tail_len)
    tail = (np.sin(2 * np.pi * 2000 * tail_t) * 0.4 +
            np.sin(2 * np.pi * 2600 * tail_t) * 0.3 +
            np.sin(2 * np.pi * 1500 * tail_t) * 0.3)
    qi_noise = np.random.randn(tail_len) * 0.1
    b2, a2 = butter(3, [1000 / (sr / 2), 3500 / (sr / 2)], btype='band')
    qi_noise = filtfilt(b2, a2, qi_noise)
    tail += qi_noise
    tail *= np.exp(-tail_t * 4)
    audio = place_layer(audio, tail * 0.3, 0.80)

    audio = add_reverb(audio, [23, 37, 51, 73, 109], [0.6, 0.5, 0.4, 0.3, 0.2], 0.3)
    audio = normalize(audio, -3)
    return fade_out(audio, int(0.3 * sr))

def generate_cover_bell():
    """钟声音效 2.8s — 远处古刹钟声"""
    sr = SAMPLE_RATE
    duration = 2.8
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    bell = (np.sin(2 * np.pi * 180 * t) * 0.35 +
            np.sin(2 * np.pi * 360 * t) * 0.25 +
            np.sin(2 * np.pi * 540 * t) * 0.15 +
            np.sin(2 * np.pi * 720 * t) * 0.10 +
            np.sin(2 * np.pi * 90 * t) * 0.15)
    bell *= np.exp(-t * 0.8)

    strike_len = int(0.15 * sr)
    strike_t = np.linspace(0, 0.15, strike_len)
    strike = np.random.randn(strike_len) * np.exp(-np.linspace(0, 20, strike_len))
    b, a = butter(3, [800 / (sr / 2), 3000 / (sr / 2)], btype='band')
    strike = filtfilt(b, a, strike)

    b2, a2 = butter(2, 2000 / (sr / 2), btype='low')
    bell_filtered = filtfilt(b2, a2, bell)

    audio[:strike_len] += strike * 0.3
    audio[:len(bell_filtered)] += bell_filtered * 0.7

    audio = add_reverb(audio, [50, 90, 140, 210, 300, 430, 600],
                       [0.6, 0.5, 0.45, 0.35, 0.3, 0.2, 0.15], 0.5)
    audio = normalize(audio, -12)
    return fade_out(audio, int(0.8 * sr))

# ─── 战斗核心音效 ──────────────────────────────────────────

def generate_card_play():
    """SFX-01: 出牌音效 0.22s"""
    sr = SAMPLE_RATE
    duration = 0.22
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    tak = np.sin(2 * np.pi * 3500 * t) * 0.6 + np.sin(2 * np.pi * 4200 * t) * 0.3
    tak *= np.exp(-t * 25)
    audio += tak * 0.7

    click_len = int(0.01 * sr)
    click = np.random.randn(click_len) * np.exp(-np.linspace(0, 50, click_len))
    b, a = butter(4, 3000 / (sr / 2), btype='high')
    click = filtfilt(b, a, click)
    audio[:click_len] += click * 0.3

    shimmer_len = int(0.12 * sr)
    shimmer_t = np.linspace(0, 0.12, shimmer_len)
    shimmer = np.sin(2 * np.pi * 7000 * shimmer_t) * np.exp(-shimmer_t * 30) * 0.2
    audio[:shimmer_len] += shimmer * 0.15

    return normalize(audio, -12)

def generate_attack_hit():
    """SFX-02: 攻击命中 0.35s"""
    sr = SAMPLE_RATE
    duration = 0.35
    audio = np.zeros(int(sr * duration))

    # L1: 锐利嘶声
    hiss_len = int(0.08 * sr)
    hiss = np.random.randn(hiss_len) * np.exp(-np.linspace(0, 30, hiss_len))
    b, a = butter(4, [3000 / (sr / 2), 8000 / (sr / 2)], btype='band')
    hiss = filtfilt(b, a, hiss)
    audio = place_layer(audio, hiss * 0.8, 0)

    # L2: 低频冲击
    thud_len = int(0.15 * sr)
    thud_t = np.linspace(0, 0.15, thud_len)
    thud = (np.sin(2 * np.pi * 400 * thud_t) * 0.7 + np.sin(2 * np.pi * 600 * thud_t) * 0.3)
    thud *= np.exp(-thud_t * 20)
    audio = place_layer(audio, thud * 0.7, 0)

    # L3: 中频共鸣
    res_len = int(0.20 * sr)
    res_t = np.linspace(0, 0.20, res_len)
    res = np.sin(2 * np.pi * 1800 * res_t) * 0.5 + np.sin(2 * np.pi * 2500 * res_t) * 0.3
    res *= np.exp(-res_t * 10)
    audio = place_layer(audio, res * 0.4, 0.05)

    # L4: 高频尾音
    tail_len = int(0.15 * sr)
    tail_t = np.linspace(0, 0.15, tail_len)
    tail = np.sin(2 * np.pi * 5000 * tail_t) * np.exp(-tail_t * 15) * 0.3
    audio = place_layer(audio, tail * 0.2, 0.15)

    audio = add_reverb(audio, [23, 37, 51], [0.4, 0.3, 0.2], 0.2)
    return normalize(audio, -6)

def generate_shield_block():
    """SFX-03: 护盾格挡 0.45s"""
    sr = SAMPLE_RATE
    duration = 0.45
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    impact = np.sin(2 * np.pi * 500 * t) * 0.5 + np.sin(2 * np.pi * 350 * t) * 0.3
    impact *= np.exp(-t * 12) * (t < 0.12).astype(float)
    audio += impact * 0.6

    bell_len = int(0.35 * sr)
    bell_t = np.linspace(0, 0.35, bell_len)
    bell = (np.sin(2 * np.pi * 1200 * bell_t) * 0.4 +
            np.sin(2 * np.pi * 1800 * bell_t) * 0.3 +
            np.sin(2 * np.pi * 2400 * bell_t) * 0.2 +
            np.sin(2 * np.pi * 900 * bell_t) * 0.1)
    bell *= np.exp(-bell_t * 5)
    off = int(0.03 * sr)
    audio[off:off + bell_len] += bell * 0.7

    scat_len = int(0.20 * sr)
    scat_t = np.linspace(0, 0.20, scat_len)
    scatter = np.sin(2 * np.pi * 4000 * scat_t) * np.exp(-scat_t * 12) * 0.2
    off2 = int(0.20 * sr)
    audio[off2:off2 + scat_len] += scatter * 0.2

    audio = add_reverb(audio, [30, 50, 80, 120], [0.5, 0.4, 0.3, 0.2], 0.3)
    return normalize(audio, -10)

def generate_enemy_attack():
    """SFX-04: 敌人攻击 0.32s"""
    sr = SAMPLE_RATE
    duration = 0.32
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    gritty = np.random.randn(len(t)) * np.exp(-t * 10)
    b, a = butter(3, [200 / (sr / 2), 1200 / (sr / 2)], btype='band')
    gritty = filtfilt(b, a, gritty)
    audio += gritty * 0.6

    shock = np.sin(2 * np.pi * 200 * t) * 0.6 + np.sin(2 * np.pi * 150 * t) * 0.4
    shock *= np.exp(-t * 15)
    audio += shock * 0.7

    dis_len = int(0.22 * sr)
    dis_t = np.linspace(0, 0.22, dis_len)
    dissonant = (np.sin(2 * np.pi * 800 * dis_t) * 0.5 +
                 np.sin(2 * np.pi * 847 * dis_t) * 0.3 +  # 微失谐
                 np.sin(2 * np.pi * 1200 * dis_t) * 0.2)
    dissonant *= np.exp(-dis_t * 6)
    off = int(0.06 * sr)
    audio[off:off + dis_len] += dissonant * 0.4

    audio = add_reverb(audio, [20, 35, 55], [0.5, 0.35, 0.2], 0.15)
    return normalize(audio, -8)

def generate_victory():
    """SFX-05: 胜利音效 1.3s"""
    sr = SAMPLE_RATE
    duration = 1.3
    audio = np.zeros(int(sr * duration))

    # L1: 编钟敲击
    sl = int(0.15 * sr)
    st = np.linspace(0, 0.15, sl)
    strike = (np.sin(2 * np.pi * 2800 * st) * 0.4 +
               np.sin(2 * np.pi * 3500 * st) * 0.3 +
               np.sin(2 * np.pi * 4200 * st) * 0.2)
    strike *= np.exp(-st * 8) * np.minimum(st / 0.005, 1.0)
    audio = place_layer(audio, strike * 0.8, 0)

    # L2: 泛音爬升
    ol = int(0.40 * sr)
    ot = np.linspace(0, 0.40, ol)
    otone = (np.sin(2 * np.pi * 1500 * ot) * 0.3 + np.sin(2 * np.pi * 2000 * ot) * 0.25 +
             np.sin(2 * np.pi * 3000 * ot) * 0.2 + np.sin(2 * np.pi * 4500 * ot) * 0.15 +
             np.sin(2 * np.pi * 6000 * ot) * 0.1)
    otone *= np.minimum(ot / 0.10, 1.0) * np.exp(-ot * 2)
    audio = place_layer(audio, otone * 0.5, 0.08)

    # L3: 持续共鸣
    susl = int(0.70 * sr)
    sust = np.linspace(0, 0.70, susl)
    sustain = (np.sin(2 * np.pi * 2000 * sust) * 0.4 + np.sin(2 * np.pi * 2800 * sust) * 0.3 +
               np.sin(2 * np.pi * 3500 * sust) * 0.2)
    sustain *= np.exp(-sust * 2.5)
    audio = place_layer(audio, sustain * 0.6, 0.15)

    # L4: 余韵
    tl = int(0.60 * sr)
    tt = np.linspace(0, 0.60, tl)
    tail = np.sin(2 * np.pi * 1500 * tt) * 0.3 + np.sin(2 * np.pi * 2000 * tt) * 0.3
    tail *= np.exp(-tt * 3)
    audio = place_layer(audio, tail * 0.3, 0.55)

    audio = add_reverb(audio, [30, 50, 80, 120, 180, 260], [0.6, 0.5, 0.4, 0.35, 0.25, 0.15], 0.4)
    audio = normalize(audio, -12)
    return fade_out(audio, int(0.3 * sr))

def generate_defeat():
    """SFX-06: 失败/陨落音效 1.8s"""
    sr = SAMPLE_RATE
    duration = 1.8
    audio = np.zeros(int(sr * duration))

    # L1: 沉闷冲击
    thud_len = int(0.20 * sr)
    thud_t = np.linspace(0, 0.20, thud_len)
    thud = (np.sin(2 * np.pi * 120 * thud_t) * 0.6 + np.sin(2 * np.pi * 80 * thud_t) * 0.4 +
            np.random.randn(thud_len) * 0.15 * np.exp(-thud_t * 20))
    thud *= np.exp(-thud_t * 6) * np.minimum(thud_t / 0.008, 1.0)
    audio = place_layer(audio, thud * 0.8, 0)

    # L2: 碎裂感
    crack_len = int(0.20 * sr)
    crack_t = np.linspace(0, 0.20, crack_len)
    crack = np.random.randn(crack_len) * 0.5
    b, a = butter(3, [500 / (sr / 2), 3000 / (sr / 2)], btype='band')
    crack = filtfilt(b, a, crack)
    crack *= np.exp(-crack_t * 15) * (crack_t > 0.08).astype(float)
    audio = place_layer(audio, crack * 0.5, 0.08)

    # L3: 低频嗡鸣 (道基动摇)
    drone_len = int(1.0 * sr)
    drone_t = np.linspace(0, 1.0, drone_len)
    wobble = np.sin(2 * np.pi * 2 * drone_t) * 10
    drone = np.sin(2 * np.pi * np.cumsum(180 + wobble * 0.5) / sr) * 0.5
    drone += np.sin(2 * np.pi * 220 * drone_t) * 0.15 + np.sin(2 * np.pi * 150 * drone_t) * 0.1
    drone *= np.exp(-drone_t * 0.8)
    audio = place_layer(audio, drone * 0.6, 0.15)

    # L4: 悲凉余韵
    mourn_len = int(1.1 * sr)
    mourn_t = np.linspace(0, 1.1, mourn_len)
    mourn = (np.sin(2 * np.pi * 1200 * mourn_t) * 0.3 + np.sin(2 * np.pi * 1500 * mourn_t) * 0.3 +
             np.sin(2 * np.pi * 1800 * mourn_t) * 0.2)
    mourn *= np.exp(-mourn_t * 1.5)
    audio = place_layer(audio, mourn * 0.3, 0.70)

    audio = add_reverb(audio, [30, 55, 90, 140, 210, 300], [0.5, 0.45, 0.35, 0.3, 0.2, 0.15], 0.35)
    audio = normalize(audio, -10)
    return fade_out(audio, int(0.5 * sr))

def generate_card_draw():
    """SFX-07: 抽牌音效 0.16s"""
    sr = SAMPLE_RATE
    duration = 0.16
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    friction = np.random.randn(len(t)) * 0.3
    b, a = butter(4, [2500 / (sr / 2), 6000 / (sr / 2)], btype='band')
    friction = filtfilt(b, a, friction)
    friction *= np.exp(-t * 20)
    audio += friction * 0.7

    sl = int(0.08 * sr)
    st = np.linspace(0, 0.08, sl)
    shimmer = np.sin(2 * np.pi * 7000 * st) * np.exp(-st * 40) * 0.15
    audio[:sl] += shimmer * 0.3

    return normalize(audio, -15)

def generate_mana_fail():
    """SFX-08: 真元不足 0.18s"""
    sr = SAMPLE_RATE
    duration = 0.18
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    wump = (np.sin(2 * np.pi * 400 * t) * 0.5 + np.sin(2 * np.pi * 300 * t) * 0.3 +
            np.sin(2 * np.pi * 500 * t) * 0.2)
    wump *= np.exp(-t * 15)
    audio += wump * 0.8

    dl = int(0.12 * sr)
    dt = np.linspace(0, 0.12, dl)
    df = np.linspace(600, 350, dl)
    desc = np.sin(2 * np.pi * np.cumsum(df) / sr) * np.exp(-dt * 10) * 0.3
    off = int(0.04 * sr)
    audio[off:off + dl] += desc * 0.3

    return normalize(audio, -14)

def generate_end_turn():
    """SFX-09: 结束回合 0.30s"""
    sr = SAMPLE_RATE
    duration = 0.30
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    tap = (np.sin(2 * np.pi * 2500 * t) * 0.4 + np.sin(2 * np.pi * 3200 * t) * 0.3 +
           np.sin(2 * np.pi * 3800 * t) * 0.2)
    tap *= np.exp(-t * 8) * np.minimum(t / 0.005, 1.0)
    audio += tap * 0.7

    ol = int(0.22 * sr)
    ot = np.linspace(0, 0.22, ol)
    otone = (np.sin(2 * np.pi * 2500 * ot) * 0.3 + np.sin(2 * np.pi * 3500 * ot) * 0.3 +
             np.sin(2 * np.pi * 5000 * ot) * 0.2)
    otone *= np.exp(-ot * 6)
    off = int(0.04 * sr)
    audio[off:off + ol] += otone * 0.4

    audio = add_reverb(audio, [25, 45, 70, 100], [0.5, 0.35, 0.25, 0.15], 0.25)
    return normalize(audio, -14)

def generate_turn_start():
    """SFX-10: 回合开始 0.24s"""
    sr = SAMPLE_RATE
    duration = 0.24
    t = np.linspace(0, duration, int(sr * duration), endpoint=False)
    audio = np.zeros(int(sr * duration))

    onset = (np.sin(2 * np.pi * 3500 * t) * 0.4 + np.sin(2 * np.pi * 4200 * t) * 0.3 +
             np.sin(2 * np.pi * 5000 * t) * 0.2)
    onset *= np.exp(-t * 10) * np.minimum(t / 0.004, 1.0)
    audio += onset * 0.7

    rl = int(0.14 * sr)
    rt = np.linspace(0, 0.14, rl)
    rf = np.linspace(3000, 4500, rl)
    rise = np.sin(2 * np.pi * np.cumsum(rf) / sr) * 0.3 + np.sin(2 * np.pi * 6000 * rt) * 0.15
    rise *= np.exp(-rt * 8)
    off = int(0.02 * sr)
    audio[off:off + rl] += rise * 0.4

    audio = add_reverb(audio, [20, 40, 65], [0.4, 0.25, 0.15], 0.2)
    return normalize(audio, -14)

# ─── 主生成流程 ────────────────────────────────────────────

SFX_DEFS = [
    # (文件名, 生成函数, 任务ID)
    ('cover_sword.wav', generate_cover_sword, 'TASK-COV-013'),
    ('cover_bell.wav', generate_cover_bell, 'TASK-011'),
    ('sfx_card_play.wav', generate_card_play, 'TASK-A01-10'),
    ('sfx_attack_hit.wav', generate_attack_hit, 'TASK-A01-11'),
    ('sfx_shield_block.wav', generate_shield_block, 'TASK-A01-12'),
    ('sfx_enemy_attack.wav', generate_enemy_attack, 'TASK-A01-13'),
    ('sfx_victory.wav', generate_victory, 'TASK-A01-14'),
    ('sfx_defeat.wav', generate_defeat, 'TASK-A01-15'),
    ('sfx_card_draw.wav', generate_card_draw, 'TASK-A01-16'),
    ('sfx_mana_fail.wav', generate_mana_fail, 'TASK-A01-17'),
    ('sfx_end_turn.wav', generate_end_turn, 'TASK-A01-18'),
    ('sfx_turn_start.wav', generate_turn_start, 'TASK-A01-19'),
]

def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)

    print("=" * 60)
    print("一世仙 · 音效合成生成器")
    print("规格：WAV, 48kHz, 16bit, 单声道")
    print("=" * 60)

    for filename, gen_func, task_id in SFX_DEFS:
        filepath = os.path.join(OUTPUT_DIR, filename)
        audio = gen_func()
        sf.write(filepath, audio, SAMPLE_RATE, subtype='PCM_16')
        dur = len(audio) / SAMPLE_RATE
        size_kb = os.path.getsize(filepath) / 1024
        print(f"  ✅ [{task_id}] {filename:30s} {dur:.2f}s  {size_kb:.1f}KB")

    print("\n🎉 共生成 " + str(len(SFX_DEFS)) + " 个音效文件")

if __name__ == '__main__':
    main()
