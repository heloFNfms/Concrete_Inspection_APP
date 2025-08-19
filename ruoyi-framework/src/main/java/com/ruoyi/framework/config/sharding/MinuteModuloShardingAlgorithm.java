package com.ruoyi.framework.config.sharding;

import com.ruoyi.framework.config.properties.ShardingConfig;
import org.apache.shardingsphere.sharding.api.sharding.standard.PreciseShardingValue;
import org.apache.shardingsphere.sharding.api.sharding.standard.StandardShardingAlgorithm;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Collection;
import java.util.Date;

public class MinuteModuloShardingAlgorithm implements StandardShardingAlgorithm<Date> {

    private static final Logger logger = LoggerFactory.getLogger(MinuteModuloShardingAlgorithm.class);

    private int tableCount = 6;

    @Override
    public String doSharding(Collection<String> availableTargetNames, PreciseShardingValue<Date> shardingValue) {
        Date createTime = shardingValue.getValue();

        // 取分钟数
        int minute = extractMinute(createTime);

        int index = minute % tableCount;
        String targetTable = shardingValue.getLogicTableName() + "_" + index;

        logger.info("分片键create_time: {}, 分表索引: {}, 目标表: {}", createTime, index, targetTable);

        if (availableTargetNames.contains(targetTable)) {
            return targetTable;
        }
        throw new UnsupportedOperationException("找不到目标表：" + targetTable);
    }

    private int extractMinute(Date date) {
        // 转成 LocalDateTime
        LocalDateTime ldt = LocalDateTime.ofInstant(date.toInstant(), ZoneId.systemDefault());
        return ldt.getMinute();
    }

    @Override
    public Collection<String> doSharding(Collection<String> availableTargetNames,
                                         org.apache.shardingsphere.sharding.api.sharding.standard.RangeShardingValue<Date> shardingValue) {
        // 简单实现：范围查询时返回所有表，避免复杂范围分片
        return availableTargetNames;
    }

    @Override
    public void init() {}

    @Override
    public String getType() {
        return "CLASS_BASED";
    }

    @Override
    public java.util.Properties getProps() {
        return new java.util.Properties();
    }
}