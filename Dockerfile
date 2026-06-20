# ===== Stage 1: 导出 Godot Web 版 =====
FROM debian:bookworm-slim AS builder

ARG GODOT_VERSION=4.6
ARG GODOT_RELEASE=stable

# Godot headless 运行依赖 + 下载工具（含 audio/font 库避免静默警告）
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates wget unzip curl \
    libgl1 libglu1-mesa libpulse0 libasound2 \
    libxinerama1 libxcursor1 libxrandr2 libxi6 libxrender1 libfontconfig1 \
    && rm -rf /var/lib/apt/lists/*

# 下载 Godot editor Linux 版（带重试 + 国内代理 fallback）
RUN set -ex \
    && GH_URL="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_linux.x86_64.zip" \
    && for proxy in "" "https://gh-proxy.com/" "https://mirror.ghproxy.com/"; do \
         echo "==> 尝试下载 Godot editor: ${proxy}${GH_URL}" \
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

# 下载并安装【全部】Web 模板（Godot 4.6 需要 threads + nothreads 共 4 个 zip）
RUN set -ex \
    && TEMPLATES_DIR="/root/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_RELEASE}" \
    && mkdir -p "$TEMPLATES_DIR" \
    && TPZ_URL="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_RELEASE}/Godot_v${GODOT_VERSION}-${GODOT_RELEASE}_export_templates.tpz" \
    && for proxy in "" "https://gh-proxy.com/" "https://mirror.ghproxy.com/"; do \
         echo "==> 尝试下载 export templates: ${proxy}${TPZ_URL}" \
         && curl -fSL --retry 3 --retry-delay 5 --connect-timeout 30 --max-time 600 \
              -o /tmp/templates.tpz "${proxy}${TPZ_URL}" \
         && break \
         || sleep 3; \
       done \
    && ls -la /tmp/templates.tpz \
    && cd /tmp && unzip -o templates.tpz \
    && echo "==> .tpz 内的模板文件列表:" \
    && ls -la /tmp/templates/ \
    && cp /tmp/templates/*.zip "$TEMPLATES_DIR/" \
    && (cp /tmp/templates/_version.txt "$TEMPLATES_DIR/" 2>/dev/null \
         || echo "${GODOT_VERSION}.${GODOT_RELEASE}" > "$TEMPLATES_DIR/_version.txt") \
    && echo "==> 已安装模板列表:" \
    && ls -la "$TEMPLATES_DIR/" \
    && rm -rf /tmp/*

WORKDIR /project
COPY project/ ./

# 用 bash（dash 不支持 pipefail），先 import 资源（Godot 4 已知坑：要跑两次），再导出 Web 版
SHELL ["/bin/bash", "-c"]
RUN set -eo pipefail \
    && mkdir -p /out \
    && echo "==> 1/4 第一次导入资源（建立 .godot/imported 缓存）..." \
    && godot --headless --import 2>&1 | tail -50 \
    && echo "==> 2/4 第二次导入资源（Godot 4 单次 import 可能漏资源，二次确保完整）..." \
    && godot --headless --import 2>&1 | tail -50 \
    && echo "==> 3/4 导出 Web 版..." \
    && godot --headless --export-release "Web" /out/index.html 2>&1 | tee /tmp/export.log \
    && echo "==> 4/4 检查导出产物:" \
    && ls -la /out/ \
    && test -f /out/index.html || (echo "❌ index.html 未生成，导出失败" && cat /tmp/export.log && exit 1)
SHELL ["/bin/sh", "-c"]

# ===== Stage 2: HTTP 静态服务（自定义 serve.py 修复 wasm MIME + COOP/COEP）=====
FROM python:3.12-slim

WORKDIR /app
COPY --from=builder /out/ ./web/

# 构建时验证 index.html 真的存在，否则镜像构建失败（防止推出空镜像导致 8080 显示目录列表）
RUN test -f /app/web/index.html \
    && echo "✅ /app/web/index.html 存在, 镜像可用" \
    && ls -la /app/web/ \
    || (echo "❌ /app/web/index.html 缺失, 镜像不可用" && exit 1)

# 写一个支持 .wasm MIME + COOP/COEP 头的 HTTP 服务
RUN cat > /app/serve.py <<'PYEOF'
import http.server
import socketserver
import os

PORT = int(os.environ.get("PORT", "8080"))
WEB_DIR = "/app/web"

EXTRA_MIME = {
    ".wasm": "application/wasm",
    ".pck": "application/octet-stream",
    ".sid": "application/octet-stream",
}

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=WEB_DIR, **kwargs)

    def end_headers(self):
        # COOP/COEP：Godot Web 多线程模板需要；nothreads 模板加上也不影响
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        # 强制 index.html 不缓存，避免 CNB 推新镜像后浏览器还加载旧版本
        if self.path == "/" or self.path.endswith("index.html"):
            self.send_header("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0")
            self.send_header("Pragma", "no-cache")
            self.send_header("Expires", "0")
        super().end_headers()

    def guess_type(self, path):
        for ext, mime in EXTRA_MIME.items():
            if path.endswith(ext):
                return mime
        return super().guess_type(path)

with socketserver.TCPServer(("0.0.0.0", PORT), Handler) as httpd:
    print(f"Serving {WEB_DIR} on 0.0.0.0:{PORT}", flush=True)
    httpd.serve_forever()
PYEOF

ENV PORT=8080
EXPOSE 8080

CMD ["python", "/app/serve.py"]
