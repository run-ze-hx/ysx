# ===== Stage 1: 导出 Godot Web 版 =====
FROM debian:bookworm-slim AS builder

ARG GODOT_VERSION=4.6
ARG GODOT_RELEASE=stable

# Godot headless 运行依赖 + 下载工具
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates wget unzip \
    libgl1 libglu1-mesa libpulse0 \
    libxinerama1 libxcursor1 libxrandr2 libxi6 libxrender1 \
    && rm -rf /var/lib/apt/lists/*

# 下载 Godot editor Linux 版
RUN wget -q "https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64.zip" -O /tmp/godot.zip \
    && unzip -q /tmp/godot.zip -d /usr/local/bin/ \
    && chmod +x "/usr/local/bin/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64" \
    && ln -sf "/usr/local/bin/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64" /usr/local/bin/godot \
    && rm /tmp/godot.zip

# 安装 Web 导出模板
RUN mkdir -p "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}" \
    && wget -q "https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_export_templates.tpz" -O /tmp/templates.tpz \
    && cd /tmp && unzip -q templates.tpz \
    && cp templates/web_release.zip "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/" \
    && cp templates/_version.txt "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/" \
    && rm -rf /tmp/*

WORKDIR /project
COPY project/ ./

# 先 import 资源，再导出 Web 版到 /out
RUN mkdir -p /out \
    && godot --headless --import 2>&1 | tail -5 || true \
    && godot --headless --export-release "Web" /out/index.html 2>&1 | tee /tmp/export.log \
    && ls /out/

# ===== Stage 2: HTTP 静态服务 =====
FROM python:3.12-slim

WORKDIR /app
COPY --from=builder /out/ ./web/

# 监听端口（与 .cnb.yml launch 命令的 PORT 保持一致）
ENV PORT=8080
EXPOSE 8080

# ⚠️ 必须 --bind 0.0.0.0，否则 CNB 预览访问不到
CMD ["python", "-m", "http.server", "8080", "--directory", "web", "--bind", "0.0.0.0"]
