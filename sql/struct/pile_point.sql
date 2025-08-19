CREATE TABLE `pile_point` (
                              `point_id` bigint NOT NULL AUTO_INCREMENT COMMENT '点位ID',
                              `pile_id` bigint NOT NULL COMMENT '基桩ID',
                              `order_num` int DEFAULT '0' COMMENT '插入顺序',
                              `concrete_temp` decimal(5,2) DEFAULT '0.00' COMMENT '混凝土温度(℃)',
                              `battery_level` decimal(5,2) DEFAULT '100.00' COMMENT '传感器电量(%)',
                              `status` char(1) DEFAULT '0' COMMENT '状态（0正常 1异常）',
                              `create_by` varchar(64) DEFAULT '' COMMENT '创建者',
                              `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
                              `update_by` varchar(64) DEFAULT '' COMMENT '更新者',
                              `update_time` datetime DEFAULT NULL COMMENT '更新时间',
                              `remark` varchar(500) DEFAULT NULL COMMENT '备注',
                              PRIMARY KEY (`point_id`)
) ENGINE=InnoDB AUTO_INCREMENT=124 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='点位信息表';
