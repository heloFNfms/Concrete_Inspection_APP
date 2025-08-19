package com.ruoyi.framework.config.constants;

/**
 * 常量
 */
public class ShardingConstants {

    private ShardingConstants() {
    }

    /**
     * 标准分片Key
     */
    public static final String MONTH_STANDARD = "month_standard";

    /**
     * 复杂分片Key
     */
    public static final String MONTH_COMPLEX = "month_complex";

    /**
     * 表分片规则Key
     */
    public static final String SHARDING_ALGORITHM_KEY  = "tableShardingAlgorithm";
}
