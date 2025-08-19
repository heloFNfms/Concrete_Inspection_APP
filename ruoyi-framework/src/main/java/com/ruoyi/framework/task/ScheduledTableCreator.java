package com.ruoyi.framework.task;

import com.ruoyi.common.utils.spring.SpringUtils;
import com.ruoyi.framework.config.DruidConfig;
import com.ruoyi.framework.config.properties.DruidProperties;
import com.ruoyi.framework.config.properties.ShardingConfig;
import com.ruoyi.framework.datasource.DynamicDataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;

//@Component
public class ScheduledTableCreator {

    private static final Logger logger = LoggerFactory.getLogger(ScheduledTableCreator.class);

    @Autowired
    private DataSource dataSource;

    @Value("${pile.use-sub-table:false}")
    private boolean pileUseSubTable;

    @Value("${device.oil.use-sub-table}")
    private boolean oilUseSubTable;

    @Autowired
    private ShardingConfig shardingConfig;

    // 每天凌晨 2 点检查一次
//    @Scheduled(cron = "0 0 2 * * ?")
//    @Scheduled(cron = "0 0/1 * * * ?") // 每一分钟执行一次
    public void checkAndCreateNextMonthTable() throws SQLException {
        if (pileUseSubTable) {
            pilePointCreator();
            pileIndoorCreator();
        }
        if (oilUseSubTable) {
            oilCreator();
        }
        if (shardingConfig.isUseSubTable()) {
            // ✅ 检查是否需要新增范围（避免重复刷新）
            if (!needCreateNextMonthTable()) {
                logger.info("分表范围已包含下个月，无需重复创建");
                return;
            }

            pileIndoorCreator();
            pilePointCreator();
            oilCreator();

            // 更新分片配置
            try {
                refreshShardingConfiguration();
            } catch (Exception e) {
                logger.error("刷新 ShardingSphere 分片配置失败", e.getMessage());
            }
        }

    }

    private boolean needCreateNextMonthTable() {
        String range = shardingConfig.getTableSuffixRange(); // e.g., 202401..202407
        String[] parts = range.split("\\.\\.");
        if (parts.length != 2) return true;

        String maxSuffix = parts[1]; // 当前的最大范围
        String nextMonth = LocalDate.now().plusMonths(1).format(DateTimeFormatter.ofPattern("yyyyMM"));
        return nextMonth.compareTo(maxSuffix) > 0;
    }

    private void refreshShardingConfiguration() throws Exception {
        logger.info("开始刷新 ShardingSphere 分片配置");

        // 1. 获取当前的最小月份（起始不变）
        String range = shardingConfig.getTableSuffixRange(); // 如：202401..202407
        String[] rangeParts = range.split("\\.\\.");
        String minMonth = rangeParts[0];

        // 2. 自动更新最大月份为下个月
        String maxMonth = LocalDate.now().plusMonths(1).format(DateTimeFormatter.ofPattern("yyyyMM"));
        String newRange = minMonth + ".." + maxMonth;
        shardingConfig.setTableSuffixRange(newRange); // 自动更新配置

        // 3. 重新构建 ShardingSphere 数据源（包含新 range）
        DataSource newDataSource = SpringUtils.getBean(DruidConfig.class)
                .masterDataSource(SpringUtils.getBean(DruidProperties.class));

        // 4. 替换容器中的动态数据源
        DynamicDataSource dynamicDataSource = SpringUtils.getBean(DynamicDataSource.class);
        dynamicDataSource.setDefaultTargetDataSource(newDataSource);
        dynamicDataSource.afterPropertiesSet();

        logger.info("ShardingSphere 分片配置刷新完成，新范围: {}", newRange);
    }


    private void oilCreator() throws SQLException{
        YearMonth nextMonth = YearMonth.now().plusMonths(1);
        String tableName = "device_oil_" + nextMonth.format(DateTimeFormatter.ofPattern("yyyyMM"));

        try (Connection conn = dataSource.getConnection(); Statement stmt = conn.createStatement()) {
            String checkSql = "SHOW TABLES LIKE '" + tableName + "'";
            try (ResultSet rs = stmt.executeQuery(checkSql)) {
                if (!rs.next()) {
                    String createSql = "CREATE TABLE " + tableName + " LIKE device_oil_template;";
                    stmt.executeUpdate(createSql);
                    logger.info("✅ 自动创建了表: " + tableName);
                }
            }
        }
    }

    private void pileIndoorCreator() throws SQLException {
        YearMonth nextMonth = YearMonth.now().plusMonths(1);
        String tableName = "pile_indoor_" + nextMonth.format(DateTimeFormatter.ofPattern("yyyyMM"));

        try (Connection conn = dataSource.getConnection(); Statement stmt = conn.createStatement()) {
            String checkSql = "SHOW TABLES LIKE '" + tableName + "'";
            try (ResultSet rs = stmt.executeQuery(checkSql)) {
                if (!rs.next()) {
                    String createSql = "CREATE TABLE " + tableName + " LIKE pile_indoor_template;";
                    stmt.executeUpdate(createSql);
                    logger.info("✅ 自动创建了表: " + tableName);
                }
            }
        }
    }

    private void pilePointCreator() throws SQLException {
        YearMonth nextMonth = YearMonth.now().plusMonths(1);
        String tableName = "pile_point_" + nextMonth.format(DateTimeFormatter.ofPattern("yyyyMM"));

        try (Connection conn = dataSource.getConnection(); Statement stmt = conn.createStatement()) {
            String checkSql = "SHOW TABLES LIKE '" + tableName + "'";
            try (ResultSet rs = stmt.executeQuery(checkSql)) {
                if (!rs.next()) {
                    String createSql = "CREATE TABLE " + tableName + " LIKE pile_point_template;";
                    stmt.executeUpdate(createSql);
                    logger.info("✅ 自动创建了表: " + tableName);
                }
            }
        }
    }
}
