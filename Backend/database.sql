-- Create DB
CREATE DATABASE IF NOT EXISTS pycv_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pycv_db;

-- Users (ứng dụng có thể dùng Django auth user, nhưng để rõ ràng thêm bảng user nhẹ)
CREATE TABLE user_account (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(150) NOT NULL UNIQUE,
  email VARCHAR(254) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(200),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Profiles (thông tin cá nhân)
CREATE TABLE profile (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  headline VARCHAR(255),
  summary TEXT,
  location VARCHAR(200),
  phone VARCHAR(50),
  avatar_url VARCHAR(500),
  social_links JSON, -- e.g. {"linkedin":"...","github":"..."}
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES user_account(id) ON DELETE CASCADE
);

-- CV (một user có thể có nhiều CV / version)
CREATE TABLE cv (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  title VARCHAR(200) NOT NULL,
  slug VARCHAR(200) NOT NULL UNIQUE,
  visibility ENUM('public','private','unlisted') NOT NULL DEFAULT 'private',
  template_id BIGINT DEFAULT NULL,
  layout JSON, -- lưu cấu trúc drag-drop / elements positions
  metadata JSON, -- tags, language, last_edited_by, version
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES user_account(id) ON DELETE CASCADE
);

-- Sections: experience, education, skills, projects, certs, languages, interests, custom blocks
CREATE TABLE experience (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  title VARCHAR(255),
  company VARCHAR(255),
  start_date DATE,
  end_date DATE NULL,
  is_current BOOLEAN DEFAULT FALSE,
  location VARCHAR(200),
  description TEXT,
  order_index INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE education (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  school VARCHAR(255),
  degree VARCHAR(255),
  field_of_study VARCHAR(255),
  start_year YEAR,
  end_year YEAR,
  description TEXT,
  order_index INT DEFAULT 0,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE skill (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  name VARCHAR(150),
  level ENUM('Beginner','Intermediate','Advanced','Expert') DEFAULT 'Intermediate',
  endorsements INT DEFAULT 0,
  order_index INT DEFAULT 0,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE project (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  title VARCHAR(255),
  description TEXT,
  link VARCHAR(500),
  tech_stack JSON,
  start_date DATE,
  end_date DATE,
  order_index INT DEFAULT 0,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE certification (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  title VARCHAR(255),
  issuer VARCHAR(255),
  date_obtained DATE,
  credential_id VARCHAR(255),
  url VARCHAR(500),
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE language_skill (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  language VARCHAR(100),
  proficiency ENUM('Basic','Conversational','Fluent','Native') DEFAULT 'Conversational',
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

CREATE TABLE asset (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT,
  user_id BIGINT,
  type ENUM('image','pdf','other') DEFAULT 'image',
  url VARCHAR(1000),
  metadata JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE SET NULL,
  FOREIGN KEY (user_id) REFERENCES user_account(id) ON DELETE SET NULL
);

-- Templates table (public chia sẻ template)
CREATE TABLE template (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  author_user_id BIGINT,
  thumbnail_url VARCHAR(1000),
  template_json JSON, -- cấu trúc template + elements + styles
  is_public BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (author_user_id) REFERENCES user_account(id) ON DELETE SET NULL
);

-- Sharing/Links (unlisted sharing)
CREATE TABLE shared_cv (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  cv_id BIGINT NOT NULL,
  token VARCHAR(128) NOT NULL UNIQUE,
  expires_at DATETIME NULL,
  allow_download BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (cv_id) REFERENCES cv(id) ON DELETE CASCADE
);

-- Sample users
INSERT INTO user_account (username, email, password_hash, full_name)
VALUES 
('hau','hau@example.com','$fakehash1','Nguyen Trung Hau'),
('linh','linh@example.com','$fakehash2','Tran Thi Linh');

-- Profiles
INSERT INTO profile (user_id, headline, summary, location, phone, avatar_url, social_links)
VALUES
(1,'Fullstack Developer','Tôi là dev tập trung vào Angular + Django','Ho Chi Minh, VN','+84901234567','/media/avatars/hau.jpg','{\"github\":\"https://github.com/hau\",\"linkedin\":\"https://linkedin.com/in/hau\"}'),
(2,'Product Designer','Designer tập trung UX/UI và prototyping','Hanoi, VN','+84987654321','/media/avatars/linh.jpg','{\"dribbble\":\"...\"}');

-- Template sample
INSERT INTO template (name, author_user_id, thumbnail_url, template_json, is_public) VALUES
('Modern Minimal','1','/media/templates/modern_min_thumb.png','{\"layout\":\"two-column\",\"styles\":{\"primary\":\"#111\"}}',TRUE);

-- Create a CV for Hau
INSERT INTO cv (user_id, title, slug, visibility, template_id, layout, metadata)
VALUES
(1,'Nguyen Trung Hau - Software Engineer','nguyen-trung-hau-software-engineer','public',1,'{\"blocks\":[]}','{\"tags\":[\"frontend\",\"angular\"]}');

-- get the cv id (assume id = 1)
-- Experiences
INSERT INTO experience (cv_id, title, company, start_date, end_date, is_current, location, description, order_index)
VALUES
(1,'Frontend Engineer','ACME Tech','2022-03-01',NULL,TRUE,'Ho Chi Minh','Phát triển SPA với Angular và tích hợp REST API',1),
(1,'Intern','Startup X','2021-06-01','2021-12-01',FALSE,'Ho Chi Minh','Thực tập backend với Django',2);

-- Education
INSERT INTO education (cv_id, school, degree, field_of_study, start_year, end_year, description, order_index)
VALUES
(1,'University of Technology','B.Sc. Computer Science','Computer Science',2018,2022,'Học chuyên ngành mạng và phát triển web',1);

-- Skills
INSERT INTO skill (cv_id, name, level, endorsements, order_index)
VALUES
(1,'Angular','Advanced',10,1),
(1,'TypeScript','Advanced',8,2),
(1,'Django','Intermediate',4,3);

-- Projects
INSERT INTO project (cv_id, title, description, link, tech_stack, start_date, end_date, order_index)
VALUES
(1,'PonPlan - Family Finance App','Ứng dụng quản lý chi tiêu', 'https://github.com/hau/ponplan','[\"Angular\",\"Django\",\"Firebase\"]','2024-01-01',NULL,1);

-- Certifications
INSERT INTO certification (cv_id,title,issuer,date_obtained,credential_id,url)
VALUES
(1,'AWS Certified Cloud Practitioner','Amazon','2023-09-17','ABC-123','https://aws.amazon.com/certification');

-- Languages
INSERT INTO language_skill (cv_id, language, proficiency)
VALUES (1,'Vietnamese','Native'),(1,'English','Fluent');

-- Assets
INSERT INTO asset (cv_id, user_id, type, url, metadata)
VALUES (1,1,'image','/media/cv/1/hero.jpg','{}');

-- Shared link (unlisted)
INSERT INTO shared_cv (cv_id, token, expires_at, allow_download)
VALUES (1, 'uxtoken123abc', NULL, TRUE);

