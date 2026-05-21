#!/usr/bin/env bash
# 本机安装 MySQL 8.0 并导入 hmdp.sql（推荐 tar.gz，无需 sudo）
# 用法：bash env/scripts/setup-mysql-hmdp.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$SCRIPT_DIR/install-mysql-local-tar.sh"
bash "$SCRIPT_DIR/import-hmdp-sql.sh"
