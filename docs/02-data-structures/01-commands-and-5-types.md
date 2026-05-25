# Redis 通用命令与 5 大数据类型（入门复习版）

来源：`references/courses/heima-redis/materials/Redis-笔记资料/01-入门篇/讲义/Redis注释版/01.快速入门.md` 的 **2.Redis常见命令**（含 2.1～2.6）。

## 1. Redis 通用命令（Generic）

- **`KEYS pattern`**：查看匹配模板的 key（学习用；生产慎用，可能阻塞）
- **`DEL key [key ...]`**：删除 key
- **`EXISTS key [key ...]`**：判断 key 是否存在
- **`EXPIRE key seconds`**：为 key 设置过期时间
- **`TTL key`**：查看 key 剩余过期时间（不存在/无过期会有特殊返回值）

学习技巧：

- **`help <command>`**：查看命令说明、参数、所属 group。

## 2. String 类型

### 2.1 特点

- 最基础的 value 类型。
- value 表现形式可视为 **string / int / float** 三类（底层都是字节数组，编码不同）。
- 单个 String value 最大不超过 **512MB**。

### 2.2 常见命令

- **`SET key value`**：新增或覆盖
- **`GET key`**：读取
- **`MSET k1 v1 k2 v2 ...`** / **`MGET k1 k2 ...`**：批量写 / 读
- **`INCR key`** / **`INCRBY key n`**：整数自增
- **`INCRBYFLOAT key n`**：浮点自增（必须指定增长步长）
- **`SETNX key value`**：仅当 key 不存在才写入
- **`SETEX key seconds value`**：写入并设置 TTL

### 2.3 推荐 key 命名（避免冲突）

用 `:` 表达层级：

- `项目名:业务名:类型:id`
- 例：`heima:user:1`、`heima:product:1`

## 3. Hash 类型

### 3.1 适用场景

- 类似 Java `HashMap`：**field → value**。
- 相比 String(存 JSON) 更利于 **字段级别**的读写更新。

### 3.2 常见命令

- **`HSET key field value`**：新增/修改 field
- **`HGET key field`**：读取 field
- **`HMSET ...`** / **`HMGET ...`**：批量写 / 读（课程材料如此写；现代 Redis 更推荐 `HSET` 一次写多对 field/value）
- **`HGETALL key`**：取全部 field 与 value
- **`HKEYS key`**：取全部 field
- **`HINCRBY key field n`**：字段自增
- **`HSETNX key field value`**：仅当 field 不存在才写入

## 4. List 类型

### 4.1 特点与适用

- 类似双向链表：**有序、可重复**。
- **插入/删除快**，范围查询一般。
- 常用于：点赞列表、评论列表、消息列表等。

### 4.2 常见命令

- **`LPUSH key e [e ...]`** / **`RPUSH key e [e ...]`**：从左/右插入
- **`LPOP key`** / **`RPOP key`**：从左/右弹出
- **`LRANGE key start end`**：范围读取
- **`BLPOP`** / **`BRPOP`**：阻塞弹出（无元素时等待一段时间）

## 5. Set 类型

### 5.1 特点与适用

- 类似 Java `HashSet`：**无序、不可重复、查找快**。
- 支持集合运算：交并差。

### 5.2 常见命令

- **`SADD key m [m ...]`**：添加元素
- **`SREM key m [m ...]`**：删除元素
- **`SCARD key`**：元素数
- **`SISMEMBER key m`**：是否存在
- **`SMEMBERS key`**：取全部元素
- **`SINTER key1 key2 ...`**：交集（并/差常用 `SUNION`、`SDIFF`）

## 6. SortedSet（ZSet）类型

### 6.1 特点与适用

- 每个 member 带一个 **score**，按 score 排序。
- 典型用途：排行榜、TopN、带权重的集合统计。
- 课程材料指出底层实现常见为 **跳表（SkipList）+ Hash 表**。

### 6.2 常见命令

- **`ZADD key score member [score member ...]`**：新增或更新 score
- **`ZREM key member [member ...]`**：删除
- **`ZSCORE key member`**：查 score
- **`ZRANK key member`**：查排名（升序）
- **`ZCARD key`**：元素数
- **`ZCOUNT key min max`**：score 区间计数
- **`ZINCRBY key inc member`**：score 自增
- **`ZRANGE key start end`**：按排名范围取元素（课程材料如此描述）
- **`ZRANGEBYSCORE key min max`**：按 score 范围取元素
- **`ZDIFF` / `ZINTER` / `ZUNION`**：差/交/并

排序提示：

- 默认按 **升序**；降序通常用 `ZREVRANK`、`ZREVRANGE` 等带 `REV` 的命令。

