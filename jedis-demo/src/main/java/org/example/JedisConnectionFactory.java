package org.example;

import redis.clients.jedis.Jedis;
import redis.clients.jedis.JedisPool;
import redis.clients.jedis.JedisPoolConfig;

public final class JedisConnectionFactory {

    private static final JedisPool JEDIS_POOL;

    static {
        JedisPoolConfig poolConfig = new JedisPoolConfig();
        poolConfig.setMaxTotal(8);
        poolConfig.setMaxIdle(8);
        poolConfig.setMinIdle(0);
        poolConfig.setMaxWaitMillis(1000);

        JEDIS_POOL = new JedisPool(
                poolConfig,
                "127.0.0.1",
                6379,
                1000,
                "123321",
                0
        );
    }

    private JedisConnectionFactory() {
    }

    public static Jedis getJedis() {
        return JEDIS_POOL.getResource();
    }
}