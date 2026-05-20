# Redis Java 客户端学习笔记（入门篇）

来源：

- `references/courses/heima-redis/materials/Redis-笔记资料/01-入门篇/讲义/Redis注释版/01.快速入门.md`
- `references/courses/heima-redis/materials/Redis-笔记资料/01-入门篇/讲义/Redis注释版/Redis.md`

---

## 1. 这一章要学什么

课程的核心是三条线：

1. 认识 Java 客户端生态（Jedis / Lettuce / Redisson）
2. 先会用 Jedis，再过渡到 SpringDataRedis
3. 理解序列化策略（默认 JDK、JSON、自定义、StringRedisTemplate）

一句话目标：**不仅会调 API，还要知道“为什么这样配”**。

---

## 2. 客户端选型：先有全局观

- **Jedis / Lettuce**：偏底层命令封装，接近 Redis 原生命令风格
- **SpringDataRedis**：对 Jedis/Lettuce 做了统一抽象，日常 Spring 项目更常用
- **Redisson**：分布式结构和并发组件（Lock、Semaphore 等）更强，适合特定场景

学习建议：

- 入门先走 **Jedis -> SpringDataRedis -> 序列化策略**
- 后续做分布式锁等能力时再重点学 Redisson

---

## 3. Jedis：先跑通，再池化

## 3.1 最小闭环

步骤：

1. 引依赖（课程示例是 `jedis:3.7.0`）
2. 建连接（host/port/password/db）
3. 执行命令（如 `set/get`、`hset/hgetAll`）
4. 释放连接（`close()`）

重点：

- 连接拿到后记得 `auth` 和 `select`
- 测试结束必须 `close`，否则连接泄露

## 3.2 为什么要连接池

课程强调两点：

- Jedis 实例本身线程不安全
- 频繁创建/销毁连接开销高

所以推荐用 `JedisPool` + 工厂类统一获取连接。

常见池参数含义：

- `maxTotal`：最大连接数
- `maxIdle` / `minIdle`：空闲连接上下限
- `maxWaitMillis`：借连接等待时间

---

## 4. SpringDataRedis：项目主力方案

## 4.1 你真正常用的三步

1. 引入 `spring-boot-starter-data-redis`
2. 在 `application.yml` 配 `spring.redis.*`（host/port/password/pool）
3. 注入模板类并调用 `opsForXxx()`

常见入口：

- `opsForValue()`：String
- `opsForHash()`：Hash
- `opsForList()` / `opsForSet()` / `opsForZSet()`

---

## 5. 序列化是这章最关键的“理解点”

## 5.1 默认方案（RedisTemplate + JDK 序列化）

优点：

- 开箱即用

缺点（课程明确）：

- 可读性差
- 内存占用偏大

## 5.2 方案 A：自定义 RedisTemplate + JSON 序列化

做法：

- key 用 `RedisSerializer.string()`
- value 用 `GenericJackson2JsonRedisSerializer`

收益：

- 可读性显著提高
- 可自动反序列化为对象

代价：

- 会携带类型信息（class 元数据），有额外内存开销

## 5.3 方案 B：StringRedisTemplate + 手动 JSON

做法：

- 统一用 `StringRedisTemplate`
- 对象写入前手动 `ObjectMapper` 序列化
- 读取后手动反序列化

收益：

- 存储更轻量，不写入额外 class 元数据

代价：

- 业务代码要自己处理序列化/反序列化

结论（课程落地建议）：

- 追求通用与开发效率：方案 A
- 追求内存与可控性：方案 B（实际项目很常见）

---

## 6. 你当前环境的最小改造（按本仓库）

你现在 Redis 配置是本机：

- host: `127.0.0.1`
- port: `6379`
- password: `123321`
- db: `0`

因此在课程示例代码里，把原来的远程地址 `192.168.*` 改为 `127.0.0.1` 即可直接跑。

---

## 7. 开始实操前的检查清单

- `redis-cli ping` 返回 `PONG`
- Java 版本与项目依赖兼容（课程示例是 Java 8）
- Spring Boot 配置里密码与当前 Redis 一致
- 首次测试先做一条 `set/get`，再做 Hash，再做对象序列化

---

## 8. 下一步建议（紧接这一章）

建议你按这个顺序练：

1. Jedis 单连接写一个 `set/get` + `hset/hgetAll`
2. 改成 `JedisPool`，确认连接复用
3. 切到 `SpringDataRedis` 用 `RedisTemplate`
4. 比较两种序列化方案写入后的 Redis 内容差异

如果你愿意，我下一步可以直接给你生成一个最小可跑的 `redis-demo`（Jedis + SpringDataRedis 两套测试代码），按你当前本机 Redis 配置开箱即测。

