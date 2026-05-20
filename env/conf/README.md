# Config Samples

This folder stores shared Redis configuration samples.

## Files

| File | 用途 |
|------|------|
| `redis.conf` | Docker Compose 用（`env/docker`），含 `requirepass`、与课程一致的练习项 |
| `redis-local.conf` | **本机**后台运行：`daemonize yes`，数据在 `../data-local/` |
| `redis-local-launchd.conf` | **本机**被 LaunchAgent 加载：前台进程（`daemonize no`），勿与后台配置重复启动 |
| `redis-local.conf.bck` | `redis-local.conf` 的备份（对应课程 `cp redis.conf redis.conf.bck`） |
| `sentinel.conf.example` | Sentinel 实验样例 |
| `cluster-node.conf.example` | Cluster 节点样例 |

Copy and adjust these files when you need per-project settings.

See `../README.md` for how this maps to the course install doc.
