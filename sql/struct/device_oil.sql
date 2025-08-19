CREATE TABLE `device_oil` (
                              `oil_id` bigint NOT NULL AUTO_INCREMENT COMMENT '油量记录ID',
                              `device_id` bigint NOT NULL COMMENT '设备ID',
                              `oil_level` decimal(5,2) DEFAULT '0.00' COMMENT '油箱油量(%)',
                              `record_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '记录时间',
                              `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
                              `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `remark` varchar(500) DEFAULT NULL COMMENT '备注',
                              PRIMARY KEY (`oil_id`),
                              KEY `idx_device_time` (`device_id`,`record_time`) COMMENT '设备时间索引'
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='设备油量历史记录表';
