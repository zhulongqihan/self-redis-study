#!/usr/bin/env bash
# 解压官方 MySQL 8.0 tar.gz 到 env/local，初始化数据目录并启动（无需 sudo）
# 前置：已下载 env/local/mysql-installer/mysql-8.0.40-macos14-arm64.tar.gz
# 用法：bash env/scripts/install-mysql-local-tar.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DL_DIR="$ROOT/env/local/mysql-installer"
TAR="$DL_DIR/mysql-8.0.40-macos14-arm64.tar.gz"
TAR_URL="https://cdn.mysql.com/archives/mysql-8.0/mysql-8.0.40-macos14-arm64.tar.gz"
EXPECTED_SIZE=169081483
MYSQL_HOME="$ROOT/env/local/mysql-8.0.40"
DATA_DIR="$ROOT/env/data-local/mysql"
CONF="$ROOT/env/conf/mysql-local.cnf"
SOCKET="$DATA_DIR/mysql.sock"
PID_FILE="$DATA_DIR/mysql.pid"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-123}"

mkdir -p "$DL_DIR" "$ROOT/env/local" "$ROOT/env/data-local" "$ROOT/env/conf"

if [ ! -f "$TAR" ] || [ "$(stat -f%z "$TAR" 2>/dev/null || echo 0)" -ne "$EXPECTED_SIZE" ]; then
  echo ">> 下载 MySQL tar.gz（约 161MB）..."
  curl -L "$TAR_URL" -o "$TAR" --retry 3 --retry-delay 2
fi

if [ ! -x "$MYSQL_HOME/bin/mysqld" ]; then
  echo ">> 解压到 env/local ..."
  tar -xzf "$TAR" -C "$ROOT/env/local"
  mv "$ROOT/env/local/mysql-8.0.40-macos14-arm64" "$MYSQL_HOME"
fi

export PATH="$MYSQL_HOME/bin:$PATH"

if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<EOF
[mysqld]
basedir=$MYSQL_HOME
datadir=$DATA_DIR
port=3306
bind-address=127.0.0.1
socket=$SOCKET
pid-file=$PID_FILE
lc-messages-dir=$MYSQL_HOME/share

[client]
socket=$SOCKET
port=3306
EOF
fi

mkdir -p "$DATA_DIR"

if [ ! -d "$DATA_DIR/mysql" ]; then
  echo ">> 初始化数据目录（首次 root 无密码）..."
  "$MYSQL_HOME/bin/mysqld" --defaults-file="$CONF" --initialize-insecure --user="$(whoami)"
fi

if ! pgrep -f "mysqld.*$CONF" >/dev/null 2>&1; then
  echo ">> 启动 mysqld ..."
  "$MYSQL_HOME/bin/mysqld" --defaults-file="$CONF" --daemonize
  sleep 2
fi

echo ">> 设置 root 密码 ..."
for _ in 1 2 3 4 5; do
  if "$MYSQL_HOME/bin/mysql" --socket="$SOCKET" -uroot -e "SELECT 1" >/dev/null 2>&1; then
    "$MYSQL_HOME/bin/mysql" --socket="$SOCKET" -uroot -e \
      "ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';" 2>/dev/null || true
    break
  fi
  sleep 1
done

echo ">> MySQL 已就绪（socket: $SOCKET，密码: ${MYSQL_ROOT_PASSWORD}）"
"$MYSQL_HOME/bin/mysql" --socket="$SOCKET" -uroot -p"${MYSQL_ROOT_PASSWORD}" -e "SELECT VERSION();"
