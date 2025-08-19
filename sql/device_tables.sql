-- ----------------------------
-- 设备分组表
-- ----------------------------
drop table if exists device_group;
create table device_group (
  group_id           bigint(20)      not null auto_increment    comment '分组ID',
  group_name         varchar(30)     not null                   comment '分组名称',
  group_desc         varchar(100)    default null               comment '分组描述',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (group_id)
) engine=innodb auto_increment=100 comment = '设备分组表';

-- ----------------------------
-- 初始化设备分组数据
-- ----------------------------
INSERT INTO device_group VALUES (1, '挖掘机组', '挖掘机设备分组', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device_group VALUES (2, '推土机组', '推土机设备分组', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device_group VALUES (3, '装载机组', '装载机设备分组', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device_group VALUES (4, '运输车组', '运输车设备分组', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device_group VALUES (5, '起重机组', '起重机设备分组', 'admin', NOW(), '', NULL, NULL);

-- ----------------------------
-- 设备信息表
-- ----------------------------
drop table if exists device;
create table device (
  device_id          bigint(20)      not null auto_increment    comment '设备ID',
  group_id           bigint(20)      default null               comment '所属分组ID',
  device_code        varchar(30)     not null                   comment '设备编号',
  device_name        varchar(30)     not null                   comment '设备名称',
  oil_level          decimal(5,2)    default 0                  comment '油箱油量(%)',
  latitude           decimal(10,6)   default 0                  comment '纬度',
  longitude          decimal(10,6)   default 0                  comment '经度',
  status             char(1)         default '0'                comment '设备状态（0正常 1故障 2离线）',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (device_id)
) engine=innodb auto_increment=100 comment = '设备信息表';

-- ----------------------------
-- 初始化设备信息数据
-- ----------------------------
INSERT INTO device VALUES (1, 1, 'EXC001', '挖掘机-001', 85.5, 39.908823, 116.397428, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (2, 1, 'EXC002', '挖掘机-002', 76.3, 39.908722, 116.397529, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (3, 2, 'BUL001', '推土机-001', 92.1, 39.909012, 116.397701, '1', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (4, 2, 'BUL002', '推土机-002', 45.9, 39.909124, 116.398102, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (5, 3, 'LOD001', '装载机-001', 88.7, 39.909354, 116.398324, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (6, 3, 'LOD002', '装载机-002', 67.2, 39.909532, 116.398578, '2', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (7, 4, 'TRUCK001', '运输车-001', 93.4, 39.909745, 116.398790, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (8, 4, 'TRUCK002', '运输车-002', 72.8, 39.909912, 116.399023, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (9, 5, 'CRANE001', '起重机-001', 81.6, 39.910134, 116.399245, '0', 'admin', NOW(), '', NULL, NULL);
INSERT INTO device VALUES (10, 5, 'CRANE002', '起重机-002', 63.9, 39.910323, 116.399467, '1', 'admin', NOW(), '', NULL, NULL);

-- ----------------------------
-- 用户设备关联表
-- ----------------------------
drop table if exists user_device;
create table user_device (
  relation_id        bigint(20)      not null auto_increment    comment '关联ID',
  user_id            bigint(20)      not null                   comment '用户ID',
  device_id          bigint(20)      not null                   comment '设备ID',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (relation_id)
) engine=innodb auto_increment=100 comment = '用户设备关联表';

-- ----------------------------
-- 用户设备分组关联表
-- ----------------------------
drop table if exists user_group;
create table user_group (
  relation_id        bigint(20)      not null auto_increment    comment '关联ID',
  user_id            bigint(20)      not null                   comment '用户ID',
  group_id           bigint(20)      not null                   comment '分组ID',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (relation_id)
) engine=innodb auto_increment=100 comment = '用户设备分组关联表';

-- ----------------------------
-- 初始化用户设备分组关联数据（为admin用户分配所有设备分组）
-- ----------------------------
INSERT INTO user_group VALUES (1, 1, 1, 'admin', NOW(), '', NULL, NULL);
INSERT INTO user_group VALUES (2, 1, 2, 'admin', NOW(), '', NULL, NULL);
INSERT INTO user_group VALUES (3, 1, 3, 'admin', NOW(), '', NULL, NULL);
INSERT INTO user_group VALUES (4, 1, 4, 'admin', NOW(), '', NULL, NULL);
INSERT INTO user_group VALUES (5, 1, 5, 'admin', NOW(), '', NULL, NULL); 