#!/usr/bin/env bash
# Mac 上启动黑马点评前端（Nginx 8080 → 后端 8081）
# 用法：
#   bash env/scripts/nginx-hmdp.sh start
#   bash env/scripts/nginx-hmdp.sh stop
#   bash env/scripts/nginx-hmdp.sh status
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
HMDP_HTML="$ROOT/references/courses/heima-redis/materials/Redis-笔记资料/02-实战篇/资料/nginx-1.18.0/html/hmdp"
PREFIX="$ROOT/env/run/nginx-hmdp"
CONF_GEN="$PREFIX/nginx-hmdp.conf"
PID_FILE="$PREFIX/logs/nginx.pid"

export PATH="/Users/zhangchangyu.19/homebrew/bin:$PATH"

if ! command -v nginx >/dev/null 2>&1; then
  echo ">> 安装 nginx（Homebrew）..."
  brew install nginx
fi

MIMETYPES=""
for candidate in \
  "$(brew --prefix)/etc/nginx/mime.types" \
  "$(brew --prefix nginx 2>/dev/null)/etc/nginx/mime.types" \
  "/opt/homebrew/etc/nginx/mime.types" \
  "/usr/local/etc/nginx/mime.types"; do
  if [ -f "$candidate" ]; then
    MIMETYPES="$candidate"
    break
  fi
done
if [ -z "$MIMETYPES" ]; then
  echo "未找到 mime.types，请先 brew install nginx" >&2
  exit 1
fi

if [ ! -d "$HMDP_HTML" ]; then
  echo "未找到前端目录: $HMDP_HTML" >&2
  exit 1
fi

mkdir -p "$PREFIX/logs" "$PREFIX/tmp"/{client_body,proxy,fastcgi,uwsgi,scgi}
sed -e "s|HMDP_HTML_ROOT|$HMDP_HTML|g" \
    -e "s|MIMETYPES_PLACEHOLDER|$MIMETYPES|g" \
    -e "s|TMP_PATH|$PREFIX/tmp|g" \
    "$ROOT/env/conf/nginx-hmdp.conf" > "$CONF_GEN"

port_in_use() {
  lsof -i :8080 -sTCP:LISTEN >/dev/null 2>&1
}

start_nginx() {
  if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
    echo "Nginx 已在运行 (pid $(cat "$PID_FILE")) → http://127.0.0.1:8080"
    return
  fi
  if port_in_use; then
    echo "8080 端口已被占用（多半是已启动的 Nginx）。"
    echo "直接访问: http://127.0.0.1:8080"
    echo "若要重启: bash env/scripts/nginx-hmdp.sh stop && bash env/scripts/nginx-hmdp.sh start"
    return
  fi
  nginx -p "$PREFIX" -c "$CONF_GEN"
  echo "前端已启动: http://127.0.0.1:8080"
  echo "请确保后端已在 8081 运行（IDEA，profile=local）"
}

stop_nginx() {
  if [ -f "$PID_FILE" ]; then
    nginx -p "$PREFIX" -c "$CONF_GEN" -s stop 2>/dev/null || kill "$(cat "$PID_FILE")" 2>/dev/null || true
    rm -f "$PID_FILE"
  fi
  # 清理占用 8080 的 nginx（含 pid 文件丢失的情况）
  if port_in_use; then
    pids=$(lsof -t -i :8080 -sTCP:LISTEN 2>/dev/null | sort -u)
    if [ -n "$pids" ]; then
      kill $pids 2>/dev/null || true
      sleep 1
    fi
  fi
  if port_in_use; then
    echo "8080 仍被占用，请手动: lsof -i :8080" >&2
    exit 1
  fi
  echo "Nginx 已停止（8080 已释放）"
}

status_nginx() {
  if port_in_use; then
    echo "8080 有服务在监听 → http://127.0.0.1:8080"
    lsof -i :8080 -sTCP:LISTEN 2>/dev/null | head -3
    curl -s -o /dev/null -w "HTTP %{http_code}\n" http://127.0.0.1:8080/ || true
  else
    echo "Nginx 未运行。启动: bash env/scripts/nginx-hmdp.sh start"
  fi
}

case "${1:-status}" in
  start) start_nginx ;;
  stop) stop_nginx ;;
  status) status_nginx ;;
  *)
    echo "用法: $0 {start|stop|status}"
    exit 1
    ;;
esac
