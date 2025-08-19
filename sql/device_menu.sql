-- ----------------------------
-- 设备相关菜单
-- ----------------------------
-- 菜单 SQL
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备管理', 0, 5, 'device', null, 1, 0, 'M', '0', '0', '', 'monitor', 'admin', sysdate(), '', null, '设备管理目录');

-- 设备分组菜单
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组', 2000, 1, 'group', 'device/group/index', 1, 0, 'C', '0', '0', 'device:group:list', 'nested', 'admin', sysdate(), '', null, '设备分组菜单');

-- 设备分组按钮
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组查询', 2001, 1, '#', '', 1, 0, 'F', '0', '0', 'device:group:query', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组新增', 2001, 2, '#', '', 1, 0, 'F', '0', '0', 'device:group:add', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组修改', 2001, 3, '#', '', 1, 0, 'F', '0', '0', 'device:group:edit', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组删除', 2001, 4, '#', '', 1, 0, 'F', '0', '0', 'device:group:remove', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备分组导出', 2001, 5, '#', '', 1, 0, 'F', '0', '0', 'device:group:export', '#', 'admin', sysdate(), '', null, '');

-- 设备信息菜单
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息', 2000, 2, 'device', 'device/device/index', 1, 0, 'C', '0', '0', 'device:device:list', 'server', 'admin', sysdate(), '', null, '设备信息菜单');

-- 设备信息按钮
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息查询', 2007, 1, '#', '', 1, 0, 'F', '0', '0', 'device:device:query', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息新增', 2007, 2, '#', '', 1, 0, 'F', '0', '0', 'device:device:add', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息修改', 2007, 3, '#', '', 1, 0, 'F', '0', '0', 'device:device:edit', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息删除', 2007, 4, '#', '', 1, 0, 'F', '0', '0', 'device:device:remove', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('设备信息导出', 2007, 5, '#', '', 1, 0, 'F', '0', '0', 'device:device:export', '#', 'admin', sysdate(), '', null, '');

-- 用户设备分组关联菜单
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组', 2000, 3, 'userGroup', 'device/userGroup/index', 1, 0, 'C', '0', '0', 'device:user:group:list', 'user', 'admin', sysdate(), '', null, '用户设备分组关联菜单');

-- 用户设备分组关联按钮
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组查询', 2013, 1, '#', '', 1, 0, 'F', '0', '0', 'device:user:group:query', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组新增', 2013, 2, '#', '', 1, 0, 'F', '0', '0', 'device:user:group:add', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组修改', 2013, 3, '#', '', 1, 0, 'F', '0', '0', 'device:user:group:edit', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组删除', 2013, 4, '#', '', 1, 0, 'F', '0', '0', 'device:user:group:remove', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('用户分组导出', 2013, 5, '#', '', 1, 0, 'F', '0', '0', 'device:user:group:export', '#', 'admin', sysdate(), '', null, ''); 