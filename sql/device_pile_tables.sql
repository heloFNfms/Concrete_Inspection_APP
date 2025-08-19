-- ----------------------------
-- 基桩信息表
-- ----------------------------
drop table if exists pile;
create table pile (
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

-- ----------------------------
-- 初始化基桩信息数据
-- ----------------------------
INSERT INTO pile VALUES (1, 1, 'PILE001', '基桩-001', 39.908842, 116.397450, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile VALUES (2, 1, 'PILE002', '基桩-002', 39.908765, 116.397562, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile VALUES (3, 2, 'PILE003', '基桩-003', 39.908734, 116.397610, '0', 'admin', NOW(), '', NULL, NULL);

-- ----------------------------
-- 点位信息表
-- ----------------------------
drop table if exists pile_point;
create table pile_point (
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

-- ----------------------------
-- 初始化点位信息数据
-- ----------------------------
INSERT INTO pile_point VALUES (1, 1, 'POINT001', '点位-001', 1, 25.5, 95.0, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (2, 1, 'POINT002', '点位-002', 2, 26.3, 92.5, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (3, 1, 'POINT003', '点位-003', 3, 24.8, 93.2, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (4, 1, 'POINT004', '点位-004', 4, 25.9, 91.7, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (5, 1, 'POINT005', '点位-005', 5, 26.7, 90.3, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (6, 1, 'POINT006', '点位-006', 6, 25.2, 94.1, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (7, 2, 'POINT007', '点位-007', 1, 24.5, 96.0, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (8, 2, 'POINT008', '点位-008', 2, 25.3, 95.5, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (9, 2, 'POINT009', '点位-009', 3, 26.1, 94.2, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (10, 2, 'POINT010', '点位-010', 4, 25.7, 93.8, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (11, 2, 'POINT011', '点位-011', 5, 24.9, 92.6, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO pile_point VALUES (12, 2, 'POINT012', '点位-012', 6, 26.4, 91.9, '0', 'admin', NOW(), '', NULL, NULL); 