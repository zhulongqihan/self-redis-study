# Environment

Shared Redis runtime files live here.

## Layout

- `docker/`: Docker Compose 启动（镜像 Redis 7，配置见 `conf/redis.conf`，密码与课程一致）
- `conf/`: 本机/Docker 共用风格样例；本机主配置为 `redis-local.conf`
- `launchd/`: macOS 开机自启（对应课程 Linux `systemd`）
- `data-local/`: 本机 Redis 持久化目录（RDB/AOF）
- `run/`: 本机 pid、日志、launchd 输出
- `local/`: 本仓库内编译的 `redis-6.2.6` 二进制与源码
- `data-samples/`: 示例数据集或导入材料

---

## 与《Redis安装说明》的对照（你在 macOS 上）

| 课程步骤 | 本仓库做法 |
|---------|------------|
| 1.1 `yum install gcc tcl` | macOS：安装 Xcode 命令行工具 `xcode-select --install`；可选 `brew install tcl-tk`。源码已成功编译则可跳过。 |
| 1.2 解压 + `make && make install` | 已在 `env/local/redis-6.2.6/bin` 提供 `redis-server` / `redis-cli`；源码在 `env/local/src/redis-6.2.6` |
| 默认装进 `/usr/local/bin` | 已将上述 `bin` 加入 `~/.zshrc` 的 `PATH` |
| 1.3.2 备份 `redis.conf` | `conf/redis-local.conf.bck`（当前练习配置备份）；源码树内有 `env/local/src/redis-6.2.6/redis.conf.bck` |
| 1.3.2 指定配置后台启动 | `redis-server /Users/zhangchangyu.19/selfstudy/heimaredis/env/conf/redis-local.conf` |
| 停止（课程写 `redis-cli -u`） | **推荐**：`redis-cli -a 123321 shutdown` 或已设 `REDISCLI_AUTH` 时直接 `redis-cli shutdown`。`123321` 仅作课程密码示例。 |
| 1.3.3 `systemd` 开机自启 | macOS 使用 **LaunchAgent**，见下节 |

### 开机自启（LaunchAgent）

1. 将 plist 安装到用户目录（仅需执行一次；路径按你本机仓库为准）：

   ```bash
   cp /Users/zhangchangyu.19/selfstudy/heimaredis/env/launchd/com.heimaredis.redis.plist \
      ~/Library/LaunchAgents/com.heimaredis.redis.plist
   ```

2. 若此前手动起过 Redis，先停掉以免占端口：

   ```bash
   redis-cli -a 123321 shutdown || true
   ```

3. 载入（Ventura 及以后常用 `bootstrap`）：

   ```bash
   launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.heimaredis.redis.plist 2>/dev/null || true
   launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.heimaredis.redis.plist
   ```

4. 验证：`redis-cli ping`（若已配置 `REDISCLI_AUTH` 则无需再 `-a`）

取消开机自启：

```bash
launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.heimaredis.redis.plist
```

**说明**：launchd 使用 `conf/redis-local-launchd.conf`（`daemonize no`）。手动后台启动仍用 `redis-local.conf`（`daemonize yes`）。不要两种方式同时占同一端口。

### 命令行客户端（课程 2.1）

- `~/.zshrc` 已设置 `PATH` 与 `REDISCLI_AUTH`（与 `requirepass` 一致）。
- 常用：`redis-cli`、`redis-cli ping`、`redis-cli INFO server`

### 图形化客户端（课程 2.2）

- Windows 课程里的 RDM 安装包以课程素材为准。
- **macOS 推荐**：安装 [Redis Insight](https://redis.io/insight/)，连接 `127.0.0.1:6379`，密码填 `123321`。

---

Start with the standalone Redis setup first. Add multi-node setup only when needed.
