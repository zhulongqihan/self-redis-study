# 短信登录与 Redis 共享 Session（实战篇 · 第 1 章）

来源：`references/courses/heima-redis/materials/Redis-笔记资料/02-实战篇/讲义/Redis实战篇.md` 第 1 节；参考实现见同目录 `代码/hm-dianping/`。

配套课程项目：**黑马点评（hm-dianping）**。资料包：`02-实战篇/资料/hm-dianping.zip`、`资料/hmdp.sql`。

---

## 1. 本章在学什么

- 用手机号 + 短信验证码完成**登录 / 注册一体**。
- 先用 **HttpSession** 理解流程，再改为 **Redis + Token**，解决集群下 Session 不共享问题。
- 配合 **拦截器 + ThreadLocal** 做登录校验与 Token 续期。

---

## 2. 业务流程（先记三条线）

### 2.1 发送验证码

1. 校验手机号格式。
2. 生成 6 位验证码（课程用 Hutool `RandomUtil`）。
3. **保存验证码**（Session 版存 Session；Redis 版存 Redis）。
4. 调用短信服务发送（学习阶段通常只打日志模拟）。

### 2.2 验证码登录 / 注册

1. 校验手机号、校验验证码是否与存储一致。
2. 按手机号查用户；不存在则**自动注册**。
3. 把**登录态**写入 Session 或 Redis（Redis 版返回 **token** 给前端）。

### 2.3 校验登录状态

- Session 版：Cookie 带 `JSESSIONID` → 从 Session 取 `user`。
- Redis 版：请求头带 `authorization: token` → 从 Redis 取用户信息。

未登录则拦截（HTTP **401**），已登录则把用户放进 **ThreadLocal**，业务代码通过 `UserHolder.getUser()` 取当前用户。

---

## 3. Session 方案（理解用）

| 步骤 | 做法 |
|------|------|
| 发码 | `session.setAttribute("code", code)` |
| 登录 | 校验后 `session.setAttribute("user", user)` |
| 拦截 | `LoginInterceptor` 从 Session 取 user，写入 ThreadLocal |

**问题（1.6）**：多 Tomcat 各有一份 Session，用户打到不同机器会“丢登录态”。  
早期 **Session 拷贝** 同步成本高、有延迟 → 改用 **Redis 集中存登录态**。

---

## 4. Redis 方案（生产思路）

### 4.1 为什么用 Redis

- Redis 数据**全局共享**，任意应用节点都能读到同一份登录信息。
- 适合配合 `StringRedisTemplate`（value 全是字符串，与 Hash 字段序列化一致）。

### 4.2 Key 设计（课程常量）

见 `hm-dianping` 中 `RedisConstants`：

| 常量 | 值 | 含义 |
|------|-----|------|
| `LOGIN_CODE_KEY` | `login:code:` | 验证码前缀，完整 key：`login:code:{phone}` |
| `LOGIN_CODE_TTL` | `2` 分钟 | 验证码过期时间 |
| `LOGIN_USER_KEY` | `login:token:` | 登录 token 前缀，完整 key：`login:token:{token}` |
| `LOGIN_USER_TTL` | `36000` 分钟 | 登录态过期（很长，靠拦截器访问时刷新） |

**验证码**：`String` 结构，`SET login:code:13800138000 123456 EX 120`。

**登录用户**：`Hash` 结构，field 为 UserDTO 各字段（均转成 String），`HSETALL login:token:{uuid} ...` + `EXPIRE`。

**为何 token 当 key**：手机号不宜放 Header；随机 token **唯一且可携带**。

### 4.3 发码（Redis）

```text
SET login:code:{phone} {code}  EX 2min
```

### 4.4 登录（Redis）

```text
GET login:code:{phone}     → 与用户输入比对
查/建用户（MySQL）
生成 token（UUID）
HSETALL login:token:{token}  user字段...
EXPIRE login:token:{token}   36000min
返回 token 给前端
```

### 4.5 双拦截器（1.9 重点）

| 顺序 | 拦截器 | 路径 | 作用 |
|------|--------|------|------|
| 0 | `RefreshTokenInterceptor` | `/**` 全部 | 有 token 则加载用户到 ThreadLocal，并 **刷新 TTL**；请求结束 `removeUser` |
| 1 | `LoginInterceptor` | 需登录接口 | ThreadLocal 无用户 → **401** |

**为何需要 RefreshTokenInterceptor**：若只在“需登录”的路径刷新 TTL，用户访问公开接口时 token 不会续期，会意外过期。  
因此：**先全局尝试解析 token 并续期**，再在受保护路径上判断是否已登录。

公开路径示例（不校验登录）：`/user/code`、`/user/login`、`/shop/**` 等。

---

## 5. 安全与工程细节

- 返回前端用 **UserDTO**，去掉密码等敏感字段（`BeanUtils.copyProperties`）。
- 验证码、token 均设 **TTL**，避免 Redis 脏数据长期占用。
- ThreadLocal 必须在 `afterCompletion` **remove**，防止 Tomcat 线程池复用导致用户串号。

---

## 6. 与本仓库环境的关系

- 课程项目连的是课件里的 MySQL + Redis；你本机练习 Redis 可用 `127.0.0.1:6379`、密码 `123321`（见 `env/README.md`）。
- 完整前后端：见 `projects/HMDP-导入说明.md`；SQL 脚本：`projects/sql/hmdp.sql`；工程：`projects/hm-dianping/`。
- 若只练 Redis 命令，可用 `redis-cli` 模拟：

```bash
# 模拟发码
redis-cli -a 123321 SET login:code:13800138000 123456 EX 120

# 模拟登录后写入用户（示意）
redis-cli -a 123321 HSET login:token:abc123 id 1 nickName test
redis-cli -a 123321 EXPIRE login:token:abc123 3600
```

---

## 7. 学习顺序建议

1. 读讲义 **1.2～1.5**（Session + 拦截器 + UserDTO）。
2. 读 **1.6～1.9**（Redis 替代 Session + 双拦截器）。
3. 打开 `hm-dianping` 对照 `UserServiceImpl`、`RefreshTokenInterceptor`、`MvcConfig`。
4. 在本仓库 `projects/02-session-store/` 做精简版练习（可选）。

---

## 8. 面试 / 自测要点

- Session 共享问题的成因与 Redis 方案优劣。
- 验证码 key、登录 token key 为何这样设计。
- 为什么登录用户用 Hash 而不是 String(JSON)（字段级更新、与课程序列化方式一致）。
- 两个拦截器的顺序与职责。
- ThreadLocal 在 Web 中的使用与清理。

---

## 9. 本机跑通 hm-dianping（实操清单）

完整步骤（IDEA、`local` profile、MySQL 安装、启动验证、常见报错）见：

**`projects/HMDP-导入说明.md`**

建议顺序：

1. 安装并导入 `hmdp.sql`（`env/scripts/setup-mysql-hmdp.sh`）
2. IDEA 打开 `projects/hm-dianping`，JDK 8，**Active profiles = `local`**
3. 启动后访问 `http://localhost:8081/shop-type/list` 确认有 JSON 数据
4. 按 §7 用 `curl` 测 `/user/code`、`/user/login`
5. 对照源码：`UserServiceImpl`、`RefreshTokenInterceptor`、`MvcConfig`、`RedisConstants`

---

## 10. 相关入口

- 课程全文：`references/.../02-实战篇/讲义/Redis实战篇.md` §1
- 参考代码：`references/.../02-实战篇/代码/hm-dianping/`
- 本机运行说明：`projects/HMDP-导入说明.md`
- 练习占位：`projects/02-session-store/README.md`
