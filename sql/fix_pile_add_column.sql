-- 检查pile表是否存在
SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'device-concrete' AND table_name = 'pile';

-- 检查pile_name列是否存在
SELECT COUNT(*) FROM information_schema.columns WHERE table_schema = 'device-concrete' AND table_name = 'pile' AND column_name = 'pile_name';
 
-- 如果表存在但列不存在，添加pile_name列
ALTER TABLE pile ADD COLUMN pile_name VARCHAR(30) NOT NULL COMMENT '基桩名称' AFTER pile_code; 