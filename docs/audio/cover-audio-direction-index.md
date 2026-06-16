# 封面配乐P0资产 · 编导总览

> 关联ISSUE：#1 | 编制：配乐编导师 | 版本：v1.1

---

## 任务完成状态

| 任务ID | 资产 | 状态 | 编导文档 | 产出物 |
|--------|------|------|----------|--------|
| TASK-COV-012 | 封面主旋律BGM | ✅ **音频已交付** | [bgm-cover-theme-direction.md](./bgm-cover-theme-direction.md) | `assets/audio/bgm_cover_theme.ogg` (3.15MB) |
| TASK-COV-013 | 剑鸣音效(LOGO浮现) | ✅ 编导完成 | [sfx-cover-sword-direction.md](./sfx-cover-sword-direction.md) | 待产出 |
| TASK-COV-014 | 封面主视觉插画 | ⏳ 待美术设计师产出 | [cover_main_design.md](../../art/cover/cover_main_design.md) | `art/cover/cover_main.png` |
| TASK-COV-015 | 攻击特效帧(战斗) | ✅ 编导完成 | [battle-fx-direction.md](../art/battle-fx-direction.md) | 待美术设计师产出 |

---

## 说明

### 编导文档 vs 最终音频

编导文档定义了每个音频资产的：
- 情绪关键词与氛围
- 乐器配置与技术参数（BPM、调式、频率等）
- 详细段落结构/时域设计
- 混音与空间感方案
- **SongGeneration 提示词**（可直接填入ComfyUI）
- 制作注意事项与备选方案

最终音频文件需通过 SongGeneration(ComfyUI) 或专业音频工具生成。

### MVP优先级

- **P0（必须有）**：bgm_cover_theme（封面主旋律）✅已到位、sfx_cover_sword（剑鸣音效）
- **P1（后续补）**：bgm_cover_ambient（环境氛围音）、sfx_cover_bell（古刹钟声）
- **P2（再后续）**：sfx_cover_wind（山谷风声）

如AI生成质量不达标，编导文档中已标注各资产的"最小可用简化版本"。

### 封面BGM确认

`assets/audio/bgm_cover_theme.ogg` 已由用户确认就位（3.15MB，OGG格式），可用于TitleScene播放。

---

*下一步：将编导文档交付至资产制作流程，由美术设计师使用LTX-auto-MV生成封面主视觉和攻击特效。*
