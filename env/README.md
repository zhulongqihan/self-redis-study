# 环境（env）

这里放的是 **Redis 运行环境相关**的内容：配置文件、启动脚本、日志与数据目录等。

## Layout

- `docker/`：Docker Compose 启动（镜像 Redis 7；配置见 `conf/redis.conf`，密码与课程一致）
- `conf/`：配置样例（本机/容器各一套）；本机主配置为 `redis-local.conf`
- `launchd/`：macOS 开机自启（对应课程 Linux 的 `systemd`）
- `data-local/`：本机 Redis 持久化目录（RDB/AOF）
- `run/`：本机 pid、日志、launchd 输出
- `local/`：本仓库内编译的 `redis-6.2.6` 二进制与源码
- `data-samples/`：示例数据集或导入材料

---

## 和课程《Redis安装说明》的对应关系（macOS 版）

- **依赖安装（课程 1.1）**：macOS 用 `xcode-select --install`（能成功编译 Redis 即可，不必强行对齐 CentOS）。
- **编译安装（课程 1.2）**：本仓库已产出二进制：`env/local/redis-6.2.6/bin/redis-server`、`env/local/redis-6.2.6/bin/redis-cli`。
- **环境变量（课程提到 `/usr/local/bin`）**：已将上述 `bin` 加入你的 `~/.zshrc` 的 `PATH`。
- **备份配置（课程 1.3.2）**：对应为 `conf/redis-local.conf.bck`（当前练习配置备份）。
- **指定配置启动（课程 1.3.2）**：见下方“手动启动/停止”。
- **开机自启（课程 1.3.3 的 systemd）**：macOS 用 LaunchAgent，见下方“开机自启”。

## 手动启动 / 停止（最推荐的学习方式）

- **启动（后台）**：

```bash
redis-server /Users/zhangchangyu.19/selfstudy/heimaredis/env/conf/redis-local.conf
```

- **停止**（已设置密码 `123321`）：

```bash
redis-cli -a 123321 shutdown
```

> 你已配置 `REDISCLI_AUTH=123321` 的话，也可以直接 `redis-cli shutdown`。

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

**说明**：

- LaunchAgent 使用 `conf/redis-local-launchd.conf`（`daemonize no`，前台运行，符合 launchd 预期）
- 手动启动使用 `conf/redis-local.conf`（`daemonize yes`，后台运行）
- **不要两种方式同时启动**，会抢占同一个端口（6379）。

### 命令行客户端（课程 2.1）

- `~/.zshrc` 已设置 `PATH` 与 `REDISCLI_AUTH`（与 `requirepass` 一致）。
- 常用命令：`redis-cli`、`redis-cli ping`、`redis-cli INFO server`

### 图形化客户端（课程 2.2）

- Windows 课程里的 RDM 安装包以课程素材为准。
- macOS 推荐使用 **Redis Insight**：连接 `127.0.0.1:6379`，密码填 `123321`（应用位于 `/Applications/Redis Insight.app`）。

---

建议先把单机 Redis + 常用命令学扎实，再上哨兵/集群等多节点实验。
