#!/usr/bin/env bash
# 本仓库本地 MySQL（tar 安装）快捷命令
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="$ROOT/env/local/mysql-8.0.40/bin:$PATH"
CONF="$ROOT/env/conf/mysql-local.cnf"
SOCKET="$ROOT/env/data-local/mysql/mysql.sock"

case "${1:-status}" in
  start)
    mysqld --defaults-file="$CONF" --daemonize
    ;;
  stop)
    mysqladmin --socket="$SOCKET" -uroot -p"${MYSQL_ROOT_PASSWORD:-123}" shutdown 2>/dev/null \
      || kill "$(cat "$ROOT/env/data-local/mysql/mysql.pid" 2>/dev/null)" 2>/dev/null || true
    ;;
  status)
    if pgrep -f "mysqld.*mysql-local.cnf" >/dev/null; then
      echo "MySQL 运行中 (socket: $SOCKET)"
      mysql --socket="$SOCKET" -uroot -p"${MYSQL_ROOT_PASSWORD:-123}" -e "SELECT VERSION();" 2>/dev/null
    else
      echo "MySQL 未运行。启动: bash env/scripts/mysql-local.sh start"
    fi
    ;;
  cli)
    mysql --socket="$SOCKET" -uroot -p"${MYSQL_ROOT_PASSWORD:-123}" "${@:2}"
    ;;
  *)
    echo "用法: $0 {start|stop|status|cli}"
    exit 1
    ;;
esac
