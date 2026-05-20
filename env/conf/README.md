# 配置文件说明（env/conf）

这里集中放 **Redis / Sentinel / Cluster** 的配置样例与本机练习配置。

## Files

| 文件 | 用途 |
|------|------|
| `redis.conf` | Docker Compose 用（`env/docker` 挂载）。含 `requirepass` 等练习项 |
| `redis-local.conf` | **本机手动启动**用：`daemonize yes`（后台），数据落到 `../data-local/` |
| `redis-local-launchd.conf` | **本机开机自启**用：给 LaunchAgent 加载，`daemonize no`（前台） |
| `redis-local.conf.bck` | `redis-local.conf` 的备份（对应课程 `cp redis.conf redis.conf.bck`） |
| `sentinel.conf.example` | Sentinel 实验样例（用于后续 Lab 07） |
| `cluster-node.conf.example` | Cluster 节点样例（用于后续 Lab 08） |

需要按项目做隔离时，可以把这些文件复制到对应 `projects/*/` 里再改，避免互相影响。

更多“课程安装说明 ↔ macOS 实现”的对照，见 `../README.md`。
