# 黑马点评（hm-dianping）本机运行说明

按顺序完成即可在 macOS 上跑通后端，并先专注学习**短信登录**（第 1 章），不被秒杀订单后台线程干扰。

---

## 1. 项目与 SQL 在哪里

| 内容 | 路径 |
|------|------|
| **IDEA 打开** | `projects/hm-dianping/`（链到课程源码） |
| **数据库脚本** | `projects/sql/hmdp.sql` |
| 课程原始 SQL | `references/.../02-实战篇/资料/hmdp.sql` |
| 课程原始代码 | `references/.../02-实战篇/代码/hm-dianping/` |

`hmdp.sql` 已在仓库中补上 `create database` / `use hmdp` 后的分号，兼容 **MySQL 8**。

---

## 2. 环境准备

### 2.1 Redis（本仓库已配置）

```bash
redis-cli -a 123321 ping   # 期望 PONG
```

### 2.2 MySQL 8（首次安装）

无需 sudo，使用官方 tar 包安装到 `env/local/mysql-8.0.40`：

```bash
bash env/scripts/setup-mysql-hmdp.sh
```

或分步：

```bash
bash env/scripts/install-mysql-local-tar.sh
bash env/scripts/import-hmdp-sql.sh
```

日常启停：

```bash
bash env/scripts/mysql-local.sh status
bash env/scripts/mysql-local.sh start
```

- socket：`env/data-local/mysql/mysql.sock`
- root 密码：`123`（与课件 `application.yaml` 一致）

---

## 3. IDEA 导入与 JDK

1. **File → Open** → `heimaredis/projects/hm-dianping`
2. 等待 Maven 依赖下载完成
3. **项目结构 → Project**：SDK 选 **Zulu 8**（`1.8`），语言级别 **8**
4. **设置 → 构建工具 → Maven → 运行程序**：JRE 选 **1.8**
5. 安装并启用 **Lombok** 插件；**启用注解处理**

若编译报 `JCTree$JCImport ... qualid`，说明 IDEA 仍在用 JDK 17/21，请改回 **JDK 8** 后 **Rebuild Project**。

---

## 4. 配置 `local` profile（必做）

课件默认 Redis 为虚拟机 `192.168.150.101`，本机需用 **`local`**。

**推荐：运行配置**

1. 右上角 **HmDianPingApplication** 旁 ▼ → **编辑配置…**
2. **有效配置文件 / Active profiles** 填：`local`
3. **应用 → 确定**

**或** 在 `application.yaml` 末尾增加：

```yaml
spring:
  profiles:
    active: local
```

`application-local.yaml` 已配置：

| 组件 | 地址 |
|------|------|
| MySQL | `127.0.0.1:3306/hmdp`，`root` / `123` |
| Redis | `127.0.0.1:6379`，密码 `123321` |

### 本机相对课件的代码调整

| 文件 | 说明 |
|------|------|
| `application-local.yaml` | 本机数据源与 Redis |
| `RedissonConfig.java` | 从 `spring.redis.*` 读取地址，不再写死虚拟机 IP |
| `VoucherOrderServiceImpl.java` | `profile=local` 时**不启动**秒杀订单消费线程（`@Profile` 对 `@PostConstruct` 无效，用 `Environment` 判断） |

学到秒杀章节时，去掉 `local` profile 即可恢复订单后台线程。

---

## 5. 启动项目

1. 确认 Redis、MySQL 已启动（见 §2）
2. 主类：`com.hmdp.HmDianPingApplication`
3. 运行配置 **Active profiles = `local`**
4. 点击绿色 **▶**

命令行启动：

```bash
cd projects/hm-dianping
mvn spring-boot:run -Dspring-boot.run.profiles=local
```

**Services 窗口**：**View → Tool Windows → Services**，成功后可看到 `HmDianPingApplication :8081` **Running**。

### 启动成功的标志

控制台应出现：

```text
profile=local，已跳过秒杀订单后台线程
Started HmDianPingApplication in x.xxx seconds
```

不应再刷屏「处理订单异常」（那是秒杀章节的 Redis Stream 消费线程）。

---

## 6. 课件验证：商户分类接口

浏览器访问：

**http://localhost:8081/shop-type/list**

若返回 JSON，且 `success: true`、`data` 中有「美食」「KTV」等，说明 **MySQL + Redis + 后端** 均正常。

```bash
curl -s http://127.0.0.1:8081/shop-type/list | head -c 200
```

---

## 7. 短信登录自测（第 1 章）

```bash
# 发送验证码
curl -X POST "http://127.0.0.1:8081/user/code?phone=13686869696"

# 从 Redis 查看验证码（键名以课程为准）
redis-cli -a 123321 GET login:code:13686869696

# 登录（code 换成上一步查到的值）
curl -X POST "http://127.0.0.1:8081/user/login" \
  -H "Content-Type: application/json" \
  -d '{"phone":"13686869696","code":"你的验证码"}'
```

成功时返回 `{"success":true,"data":"<token>"}`。

笔记详见：`docs/04-scenarios/01-sms-login.md`。

---

## 8. 常见问题

| 现象 | 处理 |
|------|------|
| `Port 8081 was already in use` | IDEA 停掉旧实例；`lsof -i :8081` 后 `kill <PID>` |
| `JCTree$JCImport ... qualid` | 项目 SDK 改为 **JDK 8**，Rebuild |
| 仍刷「处理订单异常」 | 确认 **local** profile；Rebuild 后再 Run |
| 连不上 `192.168.150.101` | 未启用 `local`，见 §4 |
| `Unable to connect to 127.0.0.1:6379` | 先 `redis-cli -a 123321 ping`；检查 Redis 是否启动 |
| Stop 后 Netty/Lettuce 报错 | 正常关机残留，可忽略；完全 Stop 后再启动 |

---

## 9. 数据库表一览（`hmdp` 库，11 张）

| 表名 | 用途 |
|------|------|
| `tb_user` | 用户（手机号登录） |
| `tb_user_info` | 用户详情 |
| `tb_shop` | 商户 |
| `tb_shop_type` | 商户分类 |
| `tb_blog` | 探店笔记 |
| `tb_blog_comments` | 评论 |
| `tb_follow` | 关注 |
| `tb_voucher` | 优惠券 |
| `tb_seckill_voucher` | 秒杀券 |
| `tb_voucher_order` | 券订单 |
| `tb_sign` | 签到 |

---

## 10. 前端（Mac 对照课件）

课件 Windows 步骤是：复制 `nginx-1.18.0` → `start nginx.exe` → 浏览器访问 `http://127.0.0.1:8080`。

Mac 上 **没有 `nginx.exe`**，用 Homebrew + 本仓库脚本即可，效果相同：

| 课件（Windows） | Mac 做法 |
|-----------------|----------|
| 复制 `nginx-1.18.0` 到无中文路径 | 直接用课程目录里的 `html/hmdp`（脚本已写绝对路径） |
| `start nginx.exe` | `bash env/scripts/nginx-hmdp.sh start` |
| 访问 `http://127.0.0.1:8080` | 相同 |
| Chrome 右键「检查」→ 手机模式 | Safari/Chrome：**开发** → **响应式设计模式**（`Cmd+Option+M`） |

### 10.1 先决条件

1. **后端**已在 **8081** 运行（§5，`profile=local`）
2. 本机已装 Homebrew（你已有：`~/homebrew`）

首次会自动 `brew install nginx`。

### 10.2 启动前端

```bash
bash /Users/zhangchangyu.19/selfstudy/heimaredis/env/scripts/nginx-hmdp.sh start
```

浏览器打开：**http://127.0.0.1:8080**

- 静态页面来自：`references/.../资料/nginx-1.18.0/html/hmdp/`
- 接口 `/api/**` 由 Nginx 转发到 `http://127.0.0.1:8081`（与课件 `nginx.conf` 一致）

停止前端：

```bash
bash env/scripts/nginx-hmdp.sh stop
```

### 10.3 课件对照：Chrome 手机模式（Mac）

- **Chrome / Edge**：`Cmd + Option + I` 打开开发者工具 → 工具栏点 **手机/平板图标**（Toggle device toolbar），或 `Cmd + Shift + M`
- **Safari**：菜单 **开发 → 进入响应式设计模式**（需先在 Safari 设置里勾选「开发」菜单）

### 10.4 常见问题

| 现象 | 处理 |
|------|------|
| 8080 打不开 | `bash env/scripts/nginx-hmdp.sh status`；`brew install nginx` 后重试 start |
| 页面有、接口 502 | 后端未启动或不是 8081；确认 IDEA 里 `Started HmDianPingApplication` |
| 登录失败 | 后端 `local` profile；Redis/MySQL 正常 |
| 仅学短信登录 | 可不启前端，用 §7 的 `curl` 即可 |

仅学 Redis 短信登录时，**可不启动前端**，§6、§7 的后端接口足够。
