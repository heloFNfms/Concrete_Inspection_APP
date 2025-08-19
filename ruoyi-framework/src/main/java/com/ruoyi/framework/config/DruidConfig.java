package com.ruoyi.framework.config;

import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.*;
import java.util.logging.Logger;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.sql.DataSource;

import com.ruoyi.framework.config.constants.ShardingConstants;
import com.ruoyi.framework.config.properties.ShardingConfig;
import com.ruoyi.framework.config.sharding.PilePointShardingAlgorithm;
import org.apache.shardingsphere.driver.api.ShardingSphereDataSourceFactory;
import org.apache.shardingsphere.infra.config.algorithm.ShardingSphereAlgorithmConfiguration;
import org.apache.shardingsphere.sharding.api.config.ShardingRuleConfiguration;
import org.apache.shardingsphere.sharding.api.config.rule.ShardingTableRuleConfiguration;
import org.apache.shardingsphere.sharding.api.config.strategy.keygen.KeyGenerateStrategyConfiguration;
import org.apache.shardingsphere.sharding.api.config.strategy.sharding.StandardShardingStrategyConfiguration;
import org.apache.shardingsphere.sharding.api.sharding.standard.StandardShardingAlgorithm;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import com.alibaba.druid.pool.DruidDataSource;
import com.alibaba.druid.spring.boot.autoconfigure.DruidDataSourceBuilder;
import com.alibaba.druid.spring.boot.autoconfigure.properties.DruidStatProperties;
import com.alibaba.druid.util.Utils;
import com.ruoyi.common.enums.DataSourceType;
import com.ruoyi.common.utils.spring.SpringUtils;
import com.ruoyi.framework.config.properties.DruidProperties;
import com.ruoyi.framework.datasource.DynamicDataSource;


/**
 * druid 配置多数据源
 * 
 * @author ruoyi
 */
@Configuration
public class DruidConfig
{
    private static final Logger logger = Logger.getLogger(DruidConfig.class.getName());

    @Value("${spring.datasource.druid.master.url}")
    private String masterUrl;

    @Value("${spring.datasource.druid.master.username}")
    private String masterUsername;

    @Value("${spring.datasource.druid.master.password}")
    private String masterPassword;

    @Value("${spring.datasource.driverClassName}")
    private String driverClassName;

    @Autowired
    private ShardingConfig shardingConfig;



    @Bean
    @ConfigurationProperties("spring.datasource.druid.master")
    public DataSource masterDataSource(DruidProperties druidProperties) throws SQLException {


        // 创建真实数据源（Druid）
        DruidDataSource ds = DruidDataSourceBuilder.create().build();
        // 非分表模式直接返回 Druid 数据源
        if (!shardingConfig.isUseSubTable()) {
            return druidProperties.dataSource(ds);
        }

        ds.setUrl(masterUrl);
        ds.setUsername(masterUsername);
        ds.setPassword(masterPassword);
        ds.setDriverClassName(driverClassName);
        druidProperties.dataSource(ds);

        Map<String, DataSource> dataSourceMap = new HashMap<>();
        dataSourceMap.put("ds", ds);

        logger.info("进行分表配置: " + shardingConfig.getTableAlgorithms());

        ShardingRuleConfiguration ruleConfig = new ShardingRuleConfiguration();

        for (Map.Entry<String, String> entry : shardingConfig.getTableAlgorithms().entrySet()) {
            String tableName = entry.getKey();                    // 逻辑表名
            String algorithmClassName = entry.getValue();         // 分片算法类名
            String algorithmName = tableName + "Algorithm";       // 自定义算法名称

            // 创建表规则：ds.tableName_0..5
            ShardingTableRuleConfiguration tableRuleConfig = new ShardingTableRuleConfiguration(
                    tableName,
                    "ds." + tableName + "_${"+shardingConfig.getTableSuffixRange()+"}"
            );

            // 配置分片策略
            tableRuleConfig.setTableShardingStrategy(
                    new StandardShardingStrategyConfiguration("create_time", algorithmName)
            );

            // 设置主键生成策略：字段名为 id，使用 snowflake 算法
            tableRuleConfig.setKeyGenerateStrategy(
                    new KeyGenerateStrategyConfiguration(entry.getKey().split("_")[1]+"_id", "snowflake")
            );

            // 全局注册雪花算法（用于主键）
            Properties keyGenProps = new Properties();
            keyGenProps.setProperty("worker-id", "1"); // 配置为每台机器唯一 ID
            ruleConfig.getKeyGenerators().put("snowflake",
                    new ShardingSphereAlgorithmConfiguration("SNOWFLAKE", keyGenProps));

            // 添加到总规则中
            ruleConfig.getTables().add(tableRuleConfig);

            // 添加算法配置
            Properties algorithmProps = new Properties();
            algorithmProps.setProperty("strategy", "standard");
            algorithmProps.setProperty("algorithmClassName", algorithmClassName);

            ruleConfig.getShardingAlgorithms().put(
                    algorithmName,
                    new ShardingSphereAlgorithmConfiguration("CLASS_BASED", algorithmProps)
            );
        }

        // 创建 ShardingSphere 数据源
        return ShardingSphereDataSourceFactory.createDataSource(
                dataSourceMap,
                Collections.singleton(ruleConfig),
                new Properties()
        );
    }

    @Bean
    @ConfigurationProperties("spring.datasource.druid.slave")
    @ConditionalOnProperty(prefix = "spring.datasource.druid.slave", name = "enabled", havingValue = "true")
    public DataSource slaveDataSource(DruidProperties druidProperties)
    {
        DruidDataSource dataSource = DruidDataSourceBuilder.create().build();
        return druidProperties.dataSource(dataSource);
    }

    @Bean(name = "dynamicDataSource")
    @Primary
    public DynamicDataSource dataSource(DataSource masterDataSource)
    {
        Map<Object, Object> targetDataSources = new HashMap<>();
        targetDataSources.put(DataSourceType.MASTER.name(), masterDataSource);
        setDataSource(targetDataSources, DataSourceType.SLAVE.name(), "slaveDataSource");
        return new DynamicDataSource(masterDataSource, targetDataSources);
    }
    
    /**
     * 设置数据源
     * 
     * @param targetDataSources 备选数据源集合
     * @param sourceName 数据源名称
     * @param beanName bean名称
     */
    public void setDataSource(Map<Object, Object> targetDataSources, String sourceName, String beanName)
    {
        try
        {
            DataSource dataSource = SpringUtils.getBean(beanName);
            targetDataSources.put(sourceName, dataSource);
        }
        catch (Exception e)
        {
        }
    }

    /**
     * 去除监控页面底部的广告
     */
    @SuppressWarnings({ "rawtypes", "unchecked" })
    @Bean
    @ConditionalOnProperty(name = "spring.datasource.druid.statViewServlet.enabled", havingValue = "true")
    public FilterRegistrationBean removeDruidFilterRegistrationBean(DruidStatProperties properties)
    {
        // 获取web监控页面的参数
        DruidStatProperties.StatViewServlet config = properties.getStatViewServlet();
        // 提取common.js的配置路径
        String pattern = config.getUrlPattern() != null ? config.getUrlPattern() : "/druid/*";
        String commonJsPattern = pattern.replaceAll("\\*", "js/common.js");
        final String filePath = "support/http/resources/js/common.js";
        // 创建filter进行过滤
        Filter filter = new Filter()
        {
            @Override
            public void init(javax.servlet.FilterConfig filterConfig) throws ServletException
            {
            }
            @Override
            public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
                    throws IOException, ServletException
            {
                chain.doFilter(request, response);
                // 重置缓冲区，响应头不会被重置
                response.resetBuffer();
                // 获取common.js
                String text = Utils.readFromResource(filePath);
                // 正则替换banner, 除去底部的广告信息
                text = text.replaceAll("<a.*?banner\"></a><br/>", "");
                text = text.replaceAll("powered.*?shrek.wang</a>", "");
                response.getWriter().write(text);
            }
            @Override
            public void destroy()
            {
            }
        };
        FilterRegistrationBean registrationBean = new FilterRegistrationBean();
        registrationBean.setFilter(filter);
        registrationBean.addUrlPatterns(commonJsPattern);
        return registrationBean;
    }
}
