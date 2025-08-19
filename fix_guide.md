# 基桩管理系统错误修复指南

## 错误信息

```
Error updating database. Cause: java.sql.SQLSyntaxErrorException: Unknown column 'pile_name' in 'field list'
```

错误原因：数据库中的pile表结构不包含`pile_name`列，但应用代码中引用了这个列。

## 解决方案

### 1. 修复数据库表结构

有两种方式可以解决：

#### 方案一：添加缺失的列（如果pile表已存在）

执行以下SQL脚本：

```sql
-- 检查pile表是否存在
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = YOUR_DATABASE_NAME AND table_name = 'pile';

-- 检查pile_name列是否存在
SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = YOUR_DATABASE_NAME AND table_name = 'pile' AND column_name = 'pile_name';

-- 如果表存在但列不存在，添加pile_name列
ALTER TABLE pile ADD COLUMN pile_name VARCHAR(30) NOT NULL COMMENT '基桩名称' AFTER pile_code;
```

#### 方案二：重新创建表（如果pile表尚未创建）

执行以下SQL脚本：

```sql
-- 创建基桩信息表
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

-- 创建点位信息表
CREATE TABLE IF NOT EXISTS pile_point (
  point_id           bigint(20)      not null auto_increment    comment '点位ID',
  pile_id            bigint(20)      not null                   comment '基桩ID',
  point_code         varchar(30)     not null                   comment '点位编号',
  point_name         varchar(30)     not null                   comment '点位名称',
  depth              decimal(10,2)   default 0                  comment '点位深度(m)',
  status             char(1)         default '0'                comment '状态（0正常 1异常）',
  create_by          varchar(64)     default ''                 comment '创建者',
  create_time        datetime        default current_timestamp  comment '创建时间',
  update_by          varchar(64)     default ''                 comment '更新者',
  update_time        datetime        default null               comment '更新时间',
  remark             varchar(500)    default null               comment '备注',
  primary key (point_id)
) engine=innodb auto_increment=100 comment = '点位信息表';
```

### 2. 执行SQL脚本的方法

1. 通过MySQL命令行工具执行：
   ```bash
   mysql -u <username> -p <database_name> < fix_pile_create_tables.sql
   ```

2. 或者通过数据库管理工具（如Navicat、MySQL Workbench等）执行SQL语句。

3. 也可以在Spring Boot应用程序启动时自动执行，通过在`application.properties`中添加：
   ```properties
   spring.sql.init.mode=always
   spring.sql.init.schema-locations=classpath:sql/fix_pile_create_tables.sql
   ```

### 3. 重启应用

完成数据库修复后，重启Spring Boot应用即可。

## 其他注意事项

1. 确保修改后的数据库结构与实体类`Pile.java`保持一致。
2. 如果使用了ORM框架（如MyBatis），确保XML映射文件正确映射了数据库表的结构。
3. 如果未来需要更改数据库结构，推荐使用数据库迁移工具（如Flyway或Liquibase）进行管理，以避免类似问题。 