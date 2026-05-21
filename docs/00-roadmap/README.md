# Roadmap

Use this file as the main study tracker.

## Study Mode

- Primary material: `../../references/courses/heima-redis/`
- You do not need to write full notes by hand.
- When a topic is hard or too long, let Codex extract a simpler version into the matching folder under `../docs/`.
- Use `labs/` for command verification and `projects/` for your own practice build.

## Study Targets

- Understand Redis data model and command patterns.
- Practice the operational side: persistence, eviction, replication, sentinel, cluster.
- Build application-level projects that use Redis for real scenarios.

## Phase Plan

- Phase 1: basics and CLI
- Phase 2: data structures and TTL
- Phase 3: persistence, transactions, Lua, streams
- Phase 4: replication, sentinel, cluster
- Phase 5: scenario projects and review（**当前：实战篇**）

## Backlog

- [x] 入门篇：安装、五大数据类型、Java 客户端（Jedis / SpringDataRedis）
- [ ] Finish `labs/01-cli-and-strings/`
- [ ] Finish `labs/02-hash-list-set-zset/`
- [ ] Finish `labs/03-expire-and-eviction/`
- [ ] Start `projects/01-cache-demo/`
- [x] 实战篇导读：`docs/04-scenarios/01-sms-login.md`
- [ ] 短信登录：对照 hm-dianping 或 `projects/02-session-store/`
- [ ] 下一章：商户查询缓存（击穿 / 穿透 / 雪崩）

## Weekly Review

- What did I learn this week?
- Which commands or concepts still feel unclear?
- Which experiment should be repeated?
- Which topic should Codex summarize for me next?
