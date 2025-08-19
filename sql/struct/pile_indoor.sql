CREATE TABLE `pile_indoor` (
                               `indoor_id` bigint NOT NULL AUTO_INCREMENT COMMENT '室内环境记录ID',
                               `pile_id` bigint NOT NULL COMMENT '基桩ID',
                               `indoor_temp` decimal(5,2) DEFAULT '0.00' COMMENT '室内温度(℃)',
                               `indoor_humidity` decimal(5,2) DEFAULT '0.00' COMMENT '室内湿度(%)',
                               `co_level` decimal(5,2) DEFAULT '0.00' COMMENT 'CO浓度(ppm)',
                               `record_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '记录时间',
                               `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
                               `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                               `remark` varchar(500) DEFAULT NULL COMMENT '备注',
                               PRIMARY KEY (`indoor_id`),
                               KEY `idx_pile_time` (`pile_id`,`record_time`) COMMENT '基桩时间索引'
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='基桩室内环境记录表';
