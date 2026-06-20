# ===== Stage 1: 导出 Godot Web 版 =====
FROM debian:bookworm-slim AS builder

ARG GODOT_VERSION=4.6
ARG GODOT_RELEASE=stable

# Godot headless 运行依赖 + 下载工具
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates wget unzip curl \
    libgl1 libglu1-mesa libpulse0 \
    libxinerama1 libxcursor1 libxrandr2 libxi6 libxrender1 \
    && rm -rf /var/lib/apt/lists/*

# 下载 Godot editor Linux 版（带重试 + 国内代理 fallback）
RUN set -ex \
    && GH_URL="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64.zip" \
    && for proxy in "" "https://gh-proxy.com/" "https://mirror.ghproxy.com/"; do \
         echo "==> 尝试下载: ${proxy}${GH_URL}" \
         && curl -fSL --retry 3 --retry-delay 5 --connect-timeout 30 --max-time 600 \
              -o /tmp/godot.zip "${proxy}${GH_URL}" \
         && break \
         || sleep 3; \
       done \
    && ls -la /tmp/godot.zip \
    && unzip -o /tmp/godot.zip -d /usr/local/bin/ \
    && chmod +x "/usr/local/bin/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64" \
    && ln -sf "/usr/local/bin/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64" /usr/local/bin/godot \
    && rm /tmp/godot.zip

# 安装 Web 导出模板（带重试 + 国内代理 fallback + 详细日志）
RUN set -ex \
    && mkdir -p "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}" \
    && TPZ_URL="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_export_templates.tpz" \
    && for proxy in "" "https://gh-proxy.com/" "https://mirror.ghproxy.com/"; do \
         echo "==> 尝试下载: ${proxy}${TPZ_URL}" \
         && curl -fSL --retry 3 --retry-delay 5 --connect-timeout 30 --max-time 600 \
              -o /tmp/templates.tpz "${proxy}${TPZ_URL}" \
         && break \
         || sleep 3; \
       done \
    && ls -la /tmp/templates.tpz \
    && cd /tmp && unzip -o templates.tpz \
    && echo "==> 解压后 templates/ 目录内容:" \
    && ls -la /tmp/templates/ \
    && cp /tmp/templates/web_release.zip "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/" \
    && (cp /tmp/templates/_version.txt "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/" 2>/dev/null \
         || echo "${GODOT_VERSION}.${GODOT_RELEASE}" > "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/_version.txt") \
    && echo "==> 已安装模板列表:" \
    && ls -la "/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}/" \
    && rm -rf /tmp/*

WORKDIR /project
COPY project/ ./

# 先 import 资源，再导出 Web 版到 /out
# 用 bash 替代 sh（dash 不支持 pipefail），让 godot 失败时整个 RUN 失败
SHELL ["/bin/bash", "-c"]
RUN set -eo pipefail \
    && mkdir -p /out \
    && echo "==> 1/3 导入资源..." \
    && (godot --headless --import 2>&1 | tail -30 || true) \
    && echo "==> 2/3 导出 Web 版..." \
    && godot --headless --export-release "Web" /out/index.html 2>&1 | tee /tmp/export.log \
    && echo "==> 3/3 检查导出产物:" \
    && ls -la /out/ \
    && test -f /out/index.html || (echo "❌ index.html 未生成，导出失败" && cat /tmp/export.log && exit 1)
SHELL ["/bin/sh", "-c"]

# ===== Stage 2: HTTP 静态服务 =====
FROM python:3.12-slim

WORKDIR /app
COPY --from=builder /out/ ./web/

# 监听端口（与 .cnb.yml launch 命令的 PORT 保持一致）
ENV PORT=8080
EXPOSE 8080

# ⚠️ 必须 --bind 0.0.0.0，否则 CNB 预览访问不到
CMD ["python", "-m", "http.server", "8080", "--directory", "web", "--bind", "0.0.0.0"]
