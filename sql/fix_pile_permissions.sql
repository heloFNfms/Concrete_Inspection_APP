-- 检查基桩菜单是否存在
SELECT COUNT(*) FROM sys_menu WHERE perms = 'device:pile:list';

-- 如果不存在，则添加基桩菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理', 2000, 4, 'pile', 'device/pile/index', 1, 0, 'C', '0', '0', 'device:pile:list', 'build', 'admin', NOW(), '', NULL, '基桩管理菜单'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:list');

-- 添加基桩按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理查询', (SELECT menu_id FROM sys_menu WHERE perms = 'device:pile:list'), 1, '#', '', 1, 0, 'F', '0', '0', 'device:pile:query', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理新增', (SELECT menu_id FROM sys_menu WHERE perms = 'device:pile:list'), 2, '#', '', 1, 0, 'F', '0', '0', 'device:pile:add', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理修改', (SELECT menu_id FROM sys_menu WHERE perms = 'device:pile:list'), 3, '#', '', 1, 0, 'F', '0', '0', 'device:pile:edit', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理删除', (SELECT menu_id FROM sys_menu WHERE perms = 'device:pile:list'), 4, '#', '', 1, 0, 'F', '0', '0', 'device:pile:remove', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:remove');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '基桩管理导出', (SELECT menu_id FROM sys_menu WHERE perms = 'device:pile:list'), 5, '#', '', 1, 0, 'F', '0', '0', 'device:pile:export', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:pile:export');

-- 检查点位菜单是否存在
SELECT COUNT(*) FROM sys_menu WHERE perms = 'device:point:list';

-- 如果不存在，则添加点位菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理', 2000, 5, 'point', 'device/point/index', 1, 0, 'C', '1', '0', 'device:point:list', 'drag', 'admin', NOW(), '', NULL, '点位管理菜单'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:list');

-- 添加点位按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理查询', (SELECT menu_id FROM sys_menu WHERE perms = 'device:point:list'), 1, '#', '', 1, 0, 'F', '0', '0', 'device:point:query', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理新增', (SELECT menu_id FROM sys_menu WHERE perms = 'device:point:list'), 2, '#', '', 1, 0, 'F', '0', '0', 'device:point:add', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理修改', (SELECT menu_id FROM sys_menu WHERE perms = 'device:point:list'), 3, '#', '', 1, 0, 'F', '0', '0', 'device:point:edit', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理删除', (SELECT menu_id FROM sys_menu WHERE perms = 'device:point:list'), 4, '#', '', 1, 0, 'F', '0', '0', 'device:point:remove', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:remove');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '点位管理导出', (SELECT menu_id FROM sys_menu WHERE perms = 'device:point:list'), 5, '#', '', 1, 0, 'F', '0', '0', 'device:point:export', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:point:export');

-- 添加传感器数据菜单
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据', 2000, 6, 'data', 'device/data/index', 1, 0, 'C', '1', '0', 'device:data:list', 'time', 'admin', NOW(), '', NULL, '传感器数据菜单'
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:list');

-- 添加传感器数据按钮权限
INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据查询', (SELECT menu_id FROM sys_menu WHERE perms = 'device:data:list'), 1, '#', '', 1, 0, 'F', '0', '0', 'device:data:query', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:query');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据新增', (SELECT menu_id FROM sys_menu WHERE perms = 'device:data:list'), 2, '#', '', 1, 0, 'F', '0', '0', 'device:data:add', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:add');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据修改', (SELECT menu_id FROM sys_menu WHERE perms = 'device:data:list'), 3, '#', '', 1, 0, 'F', '0', '0', 'device:data:edit', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:edit');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据删除', (SELECT menu_id FROM sys_menu WHERE perms = 'device:data:list'), 4, '#', '', 1, 0, 'F', '0', '0', 'device:data:remove', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:remove');

INSERT INTO sys_menu (menu_name, parent_id, order_num, path, component, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark)
SELECT '传感器数据导出', (SELECT menu_id FROM sys_menu WHERE perms = 'device:data:list'), 5, '#', '', 1, 0, 'F', '0', '0', 'device:data:export', '#', 'admin', NOW(), '', NULL, ''
FROM dual
WHERE NOT EXISTS (SELECT 1 FROM sys_menu WHERE perms = 'device:data:export');

-- 为超级管理员角色赋予所有菜单权限
INSERT INTO sys_role_menu(role_id, menu_id) 
SELECT 1, menu_id FROM sys_menu 
WHERE perms LIKE 'device:pile:%' OR perms LIKE 'device:point:%'
AND menu_id NOT IN (SELECT menu_id FROM sys_role_menu WHERE role_id = 1); 