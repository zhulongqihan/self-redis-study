# Project 02: Session Store（短信登录 / Token 登录态）

## Goal

用 Redis 实现「手机号 + 验证码」登录态，理解实战篇第 1 章（短信登录）的核心流程。

## 与课程的关系

- 讲义：`docs/04-scenarios/01-sms-login.md`
- 完整项目：`references/courses/heima-redis/materials/Redis-笔记资料/02-实战篇/代码/hm-dianping/`

## Scope（精简练习时可只做 Redis 部分）

- 验证码：`login:code:{phone}`，String，短 TTL（如 2 分钟）
- 登录态：`login:token:{token}`，Hash 存 UserDTO 字段，长 TTL + 访问刷新
- 双拦截器思路：全局刷新 token + 受保护路径 401

## Milestones

- [ ] 阅读 `01-sms-login.md` 并对照 hm-dianping 代码
- [ ] 用 `redis-cli` 模拟发码、登录 key 的写入与过期
- [ ] （可选）导入 hm-dianping，跑通 `/user/code` 与 `/user/login`
- [ ] 总结：Session 方案 vs Redis 方案对比表
- [ ] 写验证步骤或测试说明

## Redis 命令自测（本机密码 123321）

```bash
redis-cli -a 123321 SET login:code:13800138000 123456 EX 120
redis-cli -a 123321 GET login:code:13800138000
redis-cli -a 123321 HSET login:token:test-token id 1 nickName demo
redis-cli -a 123321 HGETALL login:token:test-token
```
