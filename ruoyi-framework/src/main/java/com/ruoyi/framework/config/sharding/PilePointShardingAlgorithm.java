package com.ruoyi.framework.config.sharding;

import org.apache.shardingsphere.sharding.api.sharding.standard.PreciseShardingValue;
import org.apache.shardingsphere.sharding.api.sharding.standard.RangeShardingValue;
import org.apache.shardingsphere.sharding.api.sharding.standard.StandardShardingAlgorithm;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;


public class PilePointShardingAlgorithm implements StandardShardingAlgorithm<Comparable<?>> {

    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyyMM");

    private static final Logger logger = LoggerFactory.getLogger(PilePointShardingAlgorithm.class);

    @Override
    public String doSharding(Collection<String> availableTargetNames, PreciseShardingValue<Comparable<?>> shardingValue) {
        LocalDateTime time = convertToLocalDateTime(shardingValue.getValue());
        String suffix = FORMATTER.format(time);
        String targetTable = shardingValue.getLogicTableName() + "_" + suffix;

        logger.info("Sharding table: {}", targetTable);
        logger.info("Available Names: "+availableTargetNames.toString());

        if (availableTargetNames.contains(targetTable)) {
            return targetTable;
        }

        throw new IllegalArgumentException("Cannot find target table: " + targetTable);
    }

    @Override
    public Collection<String> doSharding(Collection<String> availableTargetNames, RangeShardingValue<Comparable<?>> shardingValue) {
        LocalDateTime lower = shardingValue.getValueRange().hasLowerBound()
                ? convertToLocalDateTime(shardingValue.getValueRange().lowerEndpoint())
                : LocalDateTime.now().minusMonths(1);

        LocalDateTime upper = shardingValue.getValueRange().hasUpperBound()
                ? convertToLocalDateTime(shardingValue.getValueRange().upperEndpoint())
                : LocalDateTime.now().plusMonths(1);

        Set<String> result = new HashSet<>();
        LocalDateTime cursor = lower.withDayOfMonth(1).withHour(0).withMinute(0).withSecond(0).withNano(0);

        while (!cursor.isAfter(upper)) {
            String suffix = FORMATTER.format(cursor);
            String target = shardingValue.getLogicTableName() + "_" + suffix;
            if (availableTargetNames.contains(target)) {
                result.add(target);
            }
            cursor = cursor.plusMonths(1);
        }

        if (result.isEmpty()) {
            throw new IllegalArgumentException("No matching table found for range: " + lower + " to " + upper);
        }

        return result;
    }

    private LocalDateTime convertToLocalDateTime(Object value) {
        if (value instanceof LocalDateTime) {
            return (LocalDateTime) value;
        } else if (value instanceof java.sql.Timestamp) {
            return ((java.sql.Timestamp) value).toLocalDateTime();
        } else if (value instanceof java.util.Date) {
            return ((java.util.Date) value).toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime();
        } else if (value instanceof Long) {
            return LocalDateTime.ofInstant(new Date((Long) value).toInstant(), ZoneId.systemDefault());
        }
        throw new IllegalArgumentException("Unsupported type for sharding key: " + value.getClass());
    }

    @Override
    public String getType() {
        return "CLASS_BASED";
    }

    @Override
    public Properties getProps() {
        return new Properties();
    }


    @Override
    public void init() {

    }
}
