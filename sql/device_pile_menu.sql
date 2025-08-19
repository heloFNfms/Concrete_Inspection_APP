-- ----------------------------
-- 基桩和点位相关菜单
-- ----------------------------

-- 基桩信息菜单 (隐藏菜单，不在左侧导航显示)
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理', 2000, 4, 'pile', 'device/pile/index', 1, 0, 'C', '1', '0', 'device:pile:list', 'build', 'admin', sysdate(), '', null, '基桩管理菜单');

-- 基桩信息按钮
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理查询', 2019, 1, '#', '', 1, 0, 'F', '0', '0', 'device:pile:query', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理新增', 2019, 2, '#', '', 1, 0, 'F', '0', '0', 'device:pile:add', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理修改', 2019, 3, '#', '', 1, 0, 'F', '0', '0', 'device:pile:edit', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理删除', 2019, 4, '#', '', 1, 0, 'F', '0', '0', 'device:pile:remove', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('基桩管理导出', 2019, 5, '#', '', 1, 0, 'F', '0', '0', 'device:pile:export', '#', 'admin', sysdate(), '', null, '');

-- 点位信息菜单 (隐藏菜单，不在左侧导航显示)
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理', 2000, 5, 'point', 'device/point/index', 1, 0, 'C', '1', '0', 'device:point:list', 'drag', 'admin', sysdate(), '', null, '点位管理菜单');

-- 点位信息按钮
insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理查询', 2025, 1, '#', '', 1, 0, 'F', '0', '0', 'device:point:query', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理新增', 2025, 2, '#', '', 1, 0, 'F', '0', '0', 'device:point:add', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理修改', 2025, 3, '#', '', 1, 0, 'F', '0', '0', 'device:point:edit', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理删除', 2025, 4, '#', '', 1, 0, 'F', '0', '0', 'device:point:remove', '#', 'admin', sysdate(), '', null, '');

insert into sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
values('点位管理导出', 2025, 5, '#', '', 1, 0, 'F', '0', '0', 'device:point:export', '#', 'admin', sysdate(), '', null, '');

-- 为超级管理员角色赋予所有菜单权限
INSERT INTO sys_role_menu(role_id, menu_id) 
SELECT 1, menu_id FROM sys_menu WHERE menu_id >= 2019 AND menu_id <= 2030; 