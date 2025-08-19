-- 如果pile表不存在，创建基桩信息表
CREATE TABLE IF NOT EXISTS pile (
  pile_id            bigint(20)      not null auto_increment    comment '基桩ID',
  device_id          bigint(20)      not null                   comment '设备ID',
  pile_code          varchar(30)     not null                   comment '基桩编号',
  pile_name          varchar(30)     not null                   comment '基桩名称',
  latitude           decimal(10,6)   default 0                  comment '纬度',
  longitude          decimal(10,6)   default 0                  comment '经度',
  status             char(1)         default '0'                comment '状态（0正常 1异常）',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (pile_id)
) engine=innodb auto_increment=100 comment = '基桩信息表';

-- 如果pile_point表不存在，创建点位信息表
CREATE TABLE IF NOT EXISTS pile_point (
  point_id           bigint(20)      not null auto_increment    comment '点位ID',
  pile_id            bigint(20)      not null                   comment '基桩ID',
  point_code         varchar(30)     not null                   comment '点位编号',
  point_name         varchar(30)     not null                   comment '点位名称',
  order_num          int(4)          default 0                  comment '插入顺序',
  concrete_temp      decimal(5,2)    default 0                  comment '混凝土温度(℃)',
  battery_level      decimal(5,2)    default 100                comment '传感器电量(%)',
  status             char(1)         default '0'                comment '状态（0正常 1异常）',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (point_id)
) engine=innodb auto_increment=100 comment = '点位信息表';

-- 如果sensor_data表不存在，创建传感器数据表
CREATE TABLE IF NOT EXISTS sensor_data (
  data_id            bigint(20)      not null auto_increment    comment '数据ID',
  point_id           bigint(20)      not null                   comment '点位ID',
  temperature        decimal(5,2)    default 0                  comment '温度值(℃)',
  humidity           decimal(5,2)    default 0                  comment '湿度值(%)',
  battery_level      decimal(5,2)    default 100                comment '传感器电量(%)',
  collect_time       datetime        default current_timestamp  comment '采集时间',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (data_id)
) engine=innodb auto_increment=100 comment = '传感器数据表';

-- 初始化传感器数据
INSERT INTO sensor_data (point_id, temperature, humidity, battery_level, collect_time, create_by, create_time)
VALUES 
(1, 25.6, 60.2, 95.0, DATE_SUB(NOW(), INTERVAL 5 HOUR), 'admin', NOW()),
(1, 25.8, 59.8, 94.5, DATE_SUB(NOW(), INTERVAL 4 HOUR), 'admin', NOW()),
(1, 26.1, 58.9, 94.0, DATE_SUB(NOW(), INTERVAL 3 HOUR), 'admin', NOW()),
(1, 26.3, 58.2, 93.5, DATE_SUB(NOW(), INTERVAL 2 HOUR), 'admin', NOW()),
(1, 26.5, 57.8, 93.0, DATE_SUB(NOW(), INTERVAL 1 HOUR), 'admin', NOW()),
(2, 24.9, 62.1, 92.5, DATE_SUB(NOW(), INTERVAL 5 HOUR), 'admin', NOW()),
(2, 25.1, 61.8, 92.0, DATE_SUB(NOW(), INTERVAL 4 HOUR), 'admin', NOW()),
(2, 25.3, 61.5, 91.5, DATE_SUB(NOW(), INTERVAL 3 HOUR), 'admin', NOW()),
(2, 25.6, 61.0, 91.0, DATE_SUB(NOW(), INTERVAL 2 HOUR), 'admin', NOW()),
(2, 25.8, 60.7, 90.5, DATE_SUB(NOW(), INTERVAL 1 HOUR), 'admin', NOW()); 