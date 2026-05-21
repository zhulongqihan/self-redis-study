#!/usr/bin/env bash
# 向本机 MySQL 导入 hmdp.sql（配合 install-mysql-local-tar.sh 或官方 DMG 安装）
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SQL_FILE="$ROOT/projects/sql/hmdp.sql"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-123}"
SOCKET="$ROOT/env/data-local/mysql/mysql.sock"
MYSQL_HOME="$ROOT/env/local/mysql-8.0.40"

if [ -x "$MYSQL_HOME/bin/mysql" ]; then
  export PATH="$MYSQL_HOME/bin:$PATH"
  MYSQL_ARGS=(--socket="$SOCKET" -uroot -p"${MYSQL_ROOT_PASSWORD}")
elif [ -x /usr/local/mysql/bin/mysql ]; then
  export PATH="/usr/local/mysql/bin:$PATH"
  MYSQL_ARGS=(-uroot -p"${MYSQL_ROOT_PASSWORD}")
else
  MYSQL_ARGS=(-uroot -p"${MYSQL_ROOT_PASSWORD}")
fi

echo ">> 导入 $SQL_FILE ..."
"${MYSQL_ARGS[@]}" < "$SQL_FILE"

echo ">> 验证 hmdp 库表 ..."
"${MYSQL_ARGS[@]}" -e "USE hmdp; SHOW TABLES;"

echo "完成。hm-dianping 使用 spring.profiles.active=local"
