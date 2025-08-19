-- 1. 创建device_oil表，用于记录设备油箱油量数据
CREATE TABLE device_oil (
  oil_id             bigint         NOT NULL AUTO_INCREMENT    COMMENT '油量记录ID',
  device_id          bigint         NOT NULL                   COMMENT '设备ID',
  oil_level          decimal(5,2)   DEFAULT 0                  COMMENT '油箱油量(%)',
  record_time        datetime       DEFAULT CURRENT_TIMESTAMP  COMMENT '记录时间',
  create_by          varchar(64)    DEFAULT ''                 COMMENT '创建者',
  create_time        datetime       DEFAULT CURRENT_TIMESTAMP  COMMENT '创建时间',
  remark             varchar(500)   DEFAULT NULL               COMMENT '备注',
  PRIMARY KEY (oil_id),
  INDEX idx_device_time (device_id, record_time)               COMMENT '设备时间索引'
) ENGINE=InnoDB AUTO_INCREMENT=1 COMMENT='设备油量历史记录表';

-- 2. 创建pile_indoor表，用于记录基桩室内环境数据
CREATE TABLE pile_indoor (
  indoor_id          bigint         NOT NULL AUTO_INCREMENT    COMMENT '室内环境记录ID',
  pile_id            bigint         NOT NULL                   COMMENT '基桩ID',
  indoor_temp        decimal(5,2)   DEFAULT 0                  COMMENT '室内温度(℃)',
  indoor_humidity    decimal(5,2)   DEFAULT 0                  COMMENT '室内湿度(%)',
  co_level           decimal(5,2)   DEFAULT 0                  COMMENT 'CO浓度(ppm)',
  record_time        datetime       DEFAULT CURRENT_TIMESTAMP  COMMENT '记录时间',
  create_by          varchar(64)    DEFAULT ''                 COMMENT '创建者',
  create_time        datetime       DEFAULT CURRENT_TIMESTAMP  COMMENT '创建时间',
  remark             varchar(500)   DEFAULT NULL               COMMENT '备注',
  PRIMARY KEY (indoor_id),
  INDEX idx_pile_time (pile_id, record_time)                   COMMENT '基桩时间索引'
) ENGINE=InnoDB AUTO_INCREMENT=1 COMMENT='基桩室内环境记录表';

-- 3. 从device表中迁移oil_level数据到device_oil表
INSERT INTO device_oil (device_id, oil_level, record_time, create_by, create_time)
SELECT device_id, oil_level, NOW(), create_by, create_time FROM device WHERE oil_level > 0;

-- 4. 从pile表中迁移indoor_temp, indoor_humidity, co_level数据到pile_indoor表
INSERT INTO pile_indoor (pile_id, indoor_temp, indoor_humidity, co_level, record_time, create_by, create_time)
SELECT pile_id, indoor_temp, indoor_humidity, co_level, NOW(), create_by, create_time FROM pile 
WHERE indoor_temp > 0 OR indoor_humidity > 0 OR co_level > 0;

-- 5. 修改device表，去掉oil_level, latitude, longitude, status字段
ALTER TABLE device 
  DROP COLUMN oil_level,
  DROP COLUMN latitude, 
  DROP COLUMN longitude, 
  DROP COLUMN status;

-- 6. 修改pile表，去掉pile_code, pile_name, indoor_temp, indoor_humidity, co_level, status字段
ALTER TABLE pile 
  DROP COLUMN pile_code,
  DROP COLUMN pile_name,
  DROP COLUMN indoor_temp, 
  DROP COLUMN indoor_humidity, 
  DROP COLUMN co_level, 
  DROP COLUMN status;

-- 7. 修改pile_point表，去掉pile_code, pile_name字段
ALTER TABLE pile_point
  DROP COLUMN point_code,
  DROP COLUMN point_name; 