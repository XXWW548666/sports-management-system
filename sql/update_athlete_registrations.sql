-- 为 athlete_registrations 表添加缺失的字段
-- 执行此脚本前请确保已连接到 sports_management 数据库

USE sports_management;

-- 添加团队名称字段（用于团体项目）
ALTER TABLE athlete_registrations 
ADD COLUMN team_name VARCHAR(100) AFTER event_id;

-- 添加紧急联系人字段
ALTER TABLE athlete_registrations 
ADD COLUMN emergency_contact VARCHAR(50) AFTER ranking;

-- 添加紧急联系人电话
ALTER TABLE athlete_registrations 
ADD COLUMN emergency_phone VARCHAR(20) AFTER emergency_contact;

-- 添加备注字段
ALTER TABLE athlete_registrations 
ADD COLUMN remarks TEXT AFTER emergency_phone;

-- 查看更新后的表结构
DESCRIBE athlete_registrations;
