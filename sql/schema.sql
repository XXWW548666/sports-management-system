-- 河南工业大学运动会管理系统数据库
-- 创建数据库
CREATE DATABASE IF NOT EXISTS sports_management DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sports_management;

-- 用户表
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    real_name VARCHAR(50) NOT NULL,
    user_type ENUM('admin', 'teacher', 'student') NOT NULL,
    department VARCHAR(100),  -- 学院
    major VARCHAR(100),       -- 专业
    grade VARCHAR(20),        -- 年级
    class_name VARCHAR(50),   -- 班级
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 运动会项目表
CREATE TABLE events (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    event_name VARCHAR(100) NOT NULL,
    event_type ENUM('individual', 'team') NOT NULL,  -- 个人项目/团体项目
    description TEXT,
    rules TEXT,  -- 项目规则
    event_date DATE,
    event_time TIME,
    location VARCHAR(200),
    max_participants INT,  -- 最大参与人数
    gender_limit ENUM('male', 'female', 'all'),  -- 性别限制
    participant_type ENUM('student', 'teacher', 'all'),  -- 参与者类型
    status ENUM('upcoming', 'ongoing', 'completed', 'cancelled') DEFAULT 'upcoming',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- 运动员报名表
CREATE TABLE athlete_registrations (
    registration_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    registration_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    score DECIMAL(10, 2),  -- 成绩
    ranking INT,  -- 排名
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE,
    UNIQUE KEY unique_registration (user_id, event_id)
);

-- 裁判员表
CREATE TABLE referees (
    referee_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    registration_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE,
    UNIQUE KEY unique_referee (user_id, event_id)
);

-- 志愿者表
CREATE TABLE volunteers (
    volunteer_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    event_id INT NOT NULL,
    registration_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    assigned_task VARCHAR(200),  -- 分配的任务
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES events(event_id) ON DELETE CASCADE,
    UNIQUE KEY unique_volunteer (user_id, event_id)
);

-- 评分记录表
CREATE TABLE scores (
    score_id INT PRIMARY KEY AUTO_INCREMENT,
    registration_id INT NOT NULL,
    referee_id INT NOT NULL,
    score_value DECIMAL(10, 2) NOT NULL,
    comments TEXT,
    scored_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (registration_id) REFERENCES athlete_registrations(registration_id) ON DELETE CASCADE,
    FOREIGN KEY (referee_id) REFERENCES referees(referee_id) ON DELETE CASCADE,
    UNIQUE KEY unique_score (registration_id, referee_id)
);

-- 排名表（按不同维度统计）
CREATE TABLE rankings (
    ranking_id INT PRIMARY KEY AUTO_INCREMENT,
    ranking_type ENUM('class', 'grade', 'major', 'department', 'school') NOT NULL,
    entity_name VARCHAR(100) NOT NULL,  -- 班级名、年级名等
    total_score DECIMAL(10, 2) DEFAULT 0,
    gold_medals INT DEFAULT 0,
    silver_medals INT DEFAULT 0,
    bronze_medals INT DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_ranking (ranking_type, entity_name)
);

-- 插入默认管理员账户
INSERT INTO users (username, password, real_name, user_type, department) 
VALUES ('admin', 'admin123', '系统管理员', 'admin', '信息科学与工程学院');

-- 插入测试数据
INSERT INTO users (username, password, real_name, user_type, department, major, grade, class_name, phone, email) 
VALUES 
('teacher001', 'pass123', '张老师', 'teacher', '信息科学与工程学院', NULL, NULL, NULL, '13800138001', 'zhang@haut.edu.cn'),
('student001', 'pass123', '李明', 'student', '信息科学与工程学院', '计算机科学与技术', '2021级', '计科211', '13800138002', 'liming@stu.haut.edu.cn'),
('student002', 'pass123', '王红', 'student', '信息科学与工程学院', '计算机科学与技术', '2021级', '计科211', '13800138003', 'wanghong@stu.haut.edu.cn');

-- 插入示例项目
INSERT INTO events (event_name, event_type, description, rules, event_date, event_time, location, max_participants, gender_limit, participant_type, status, created_by) 
VALUES 
('男子100米短跑', 'individual', '男子100米短跑比赛', '按照国际田径规则执行', '2025-11-15', '09:00:00', '田径场', 100, 'male', 'student', 'upcoming', 1),
('女子跳远', 'individual', '女子跳远比赛', '每人三次机会，取最好成绩', '2025-11-15', '10:30:00', '田径场', 50, 'female', 'student', 'upcoming', 1),
('4×100米接力', 'team', '男女混合4×100米接力', '每队4人，男女各2人', '2025-11-15', '14:00:00', '田径场', 20, 'all', 'student', 'upcoming', 1);
