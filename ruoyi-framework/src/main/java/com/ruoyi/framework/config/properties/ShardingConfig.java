package com.ruoyi.framework.config.properties;


import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;

@ConfigurationProperties(prefix = "sharding")
@Component
public class ShardingConfig {

    private boolean useSubTable;



    private int tableCount;

    private Map<String, String> tableAlgorithms;

    public String getTableSuffixRange() {
        return tableSuffixRange;
    }

    public void setTableSuffixRange(String tableSuffixRange) {
        this.tableSuffixRange = tableSuffixRange;
    }

    private String tableSuffixRange;

    public boolean isUseSubTable() {
        return useSubTable;
    }

    public void setUseSubTable(boolean useSubTable) {
        this.useSubTable = useSubTable;
    }

    public Map<String, String> getTableAlgorithms() {
        return tableAlgorithms;
    }

    public void setTableAlgorithms(Map<String, String> tableAlgorithms) {
        this.tableAlgorithms = tableAlgorithms;
    }

    public int getTableCount() {
        return tableCount;
    }

    public void setTableCount(int tableCount) {
        this.tableCount = tableCount;
    }
}
