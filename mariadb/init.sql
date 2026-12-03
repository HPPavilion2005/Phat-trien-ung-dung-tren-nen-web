CREATE DATABASE IF NOT EXISTS Remu2005 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE Remu2005;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    uid VARCHAR(50) NOT NULL UNIQUE,
    pwd VARCHAR(100) NOT NULL,
    fullname VARCHAR(100),
    role VARCHAR(20) DEFAULT 'student',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS dssv (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    money INT DEFAULT 0,
    secret_note VARCHAR(255)
);

INSERT IGNORE INTO users (uid, pwd, fullname, role) VALUES
('remu25', '05012005', 'Chu Trọng Tấn (Remu)', 'student'),
('admin', '123456', 'Quản Trị Viên 59KMT', 'admin'),
('tan25', '23112013', 'TrongTan', 'student');

INSERT INTO dssv (name, money, secret_note) VALUES
('Remu', 123, 'Sinh viên K235480106063 - Lớp 59KMT'),
('TrongTan', 456, 'Hoàn thành bài tập lớn'),
('Ram', 789, 'Thành viên nhóm thực hành');
