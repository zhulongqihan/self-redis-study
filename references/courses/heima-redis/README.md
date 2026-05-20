# Heima Redis 课程资料索引

这是一套导入到学习仓库中的外部课程资料。对你当前这套学习方式来说，它不只是“参考输入”，而是可以直接拿来学的主材料；我后续也会直接基于它来帮你整理、讲解和出练习。

## 结构

- `materials/Redis-笔记资料/`：原始课程目录，保留讲义、代码、资料和素材
- `packages/`：原始压缩包，便于回溯或重新解压

## 怎么用

1. 你可以直接读这里的讲义和代码，不需要先自己改写成新笔记。
2. 你看不懂或懒得整理时，直接让我指定某一篇内容，我来提炼成更短的学习版。
3. 课程里的代码和项目也保留在这里，后面我可以把它们当参考实现来帮你讲场景、拆流程、出练习。
4. `docs/` 不是要求你手写，而是我给你整理学习导图、提纲、对比表和复习版入口的地方。

## 章节导航

### 01-入门篇

- 位置：`materials/Redis-笔记资料/01-入门篇/`
- 重点内容：安装、快速入门、基础命令、简单 Java 示例
- 关键入口：
  - `讲义/Redis注释版/01.快速入门.md`
  - `资料/Redis安装说明.md`
  - `讲义/01-Redis快速入门.pptx`
  - `代码/redis-demo/`
- 建议沉淀到：
  - `docs/01-basics/`
  - `labs/01-cli-and-strings/`
  - `labs/02-hash-list-set-zset/`

### 02-实战篇

- 位置：`materials/Redis-笔记资料/02-实战篇/`
- 重点内容：短信登录、缓存、秒杀、GEO、BitMap、Set、SortedSet 等业务场景
- 关键入口：
  - `讲义/Redis实战篇.md`
  - `资料/hm-dianping.zip`
  - `代码/完整实现版代码.zip`
- 建议沉淀到：
  - `docs/04-scenarios/`
  - `projects/01-cache-demo/`
  - `projects/02-session-store/`
  - `projects/03-rate-limiter/`
  - `projects/04-delay-queue/`
  - `projects/05-distributed-lock/`

### 03-高级篇

- 位置：`materials/Redis-笔记资料/03-高级篇/`
- 重点内容：分布式缓存、多级缓存、最佳实践、主从与集群、Canal、OpenResty
- 关键入口：
  - `讲义/01-分布式缓存/Redis高级-分布式缓存.md`
  - `讲义/02-多级缓存/多级缓存.md`
  - `讲义/03-Redis最佳实践/Redis高级篇之最佳实践.md`
  - `资料/Redis集群.md`
  - `资料/安装Canal.md`
  - `资料/安装OpenResty.md`
  - `资料/案例导入说明.md`
- 建议沉淀到：
  - `docs/05-ops-and-tuning/`
  - `docs/06-advanced/`
  - `labs/07-replication-and-sentinel/`
  - `labs/08-cluster/`

### 04-原理篇

- 位置：`materials/Redis-笔记资料/04-原理篇/`
- 重点内容：Redis 数据结构、底层原理、核心机制
- 关键入口：
  - `讲义/原理篇.md`
  - `讲义/Redis原理篇.pptx`
  - `代码/redis-client-demo.zip`
- 建议沉淀到：
  - `docs/02-data-structures/`
  - `docs/03-core-features/`
  - `docs/06-advanced/`

## 使用建议

1. 先从这里找到原始讲义或代码。
2. 如果只想学习，直接读这里就可以。
3. 如果想要更短、更适合复习的版本，让 Codex 整理到 `docs/`。
4. 需要动手验证的命令或脚本，写到 `labs/`。
5. 需要自己做一版练习项目时，再落到 `projects/`。

这样课程资料会继续保留原样，而你的学习导览和练习空间也能保持清楚。
