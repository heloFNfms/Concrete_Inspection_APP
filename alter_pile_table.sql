-- 添加基桩表的室内温度、室内湿度和CO浓度字段
ALTER TABLE pile ADD COLUMN indoor_temp decimal(5,2) DEFAULT 0 COMMENT '室内温度(℃)';
ALTER TABLE pile ADD COLUMN indoor_humidity decimal(5,2) DEFAULT 0 COMMENT '室内湿度(%)';
ALTER TABLE pile ADD COLUMN co_level decimal(5,2) DEFAULT 0 COMMENT 'CO浓度(ppm)';

-- 更新测试数据
UPDATE pile SET indoor_temp = 25.5, indoor_humidity = 65.0, co_level = 0.5 WHERE pile_id = 1;
UPDATE pile SET indoor_temp = 26.2, indoor_humidity = 62.5, co_level = 0.3 WHERE pile_id = 2;
UPDATE pile SET indoor_temp = 24.8, indoor_humidity = 68.0, co_level = 0.7 WHERE pile_id = 3; 