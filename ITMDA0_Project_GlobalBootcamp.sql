-- Author: Angel Nabintu Mirindi
-- Date: 28 March 2026
-- Module: ITMDA0-11 (Database Management - MySQL)
-- Project: Global Coding Bootcamp Platform
-- Description:
-- This database system manages learners, mentors, bootcamps,
-- enrollments, assessments, resources, and system logs.
-- It includes constraints, views, stored procedures,
-- triggers, and indexes to ensure data integrity,
-- automation, and optimized performance.
-- =============================================
-- Create the main database for the system
CREATE DATABASE GlobalBootcamp;
USE GlobalBootcamp;

-- Table: Learner
-- Stores learner account details including login info,
-- subscription status, and storage limits
CREATE TABLE Learner (
    learner_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    account_status ENUM('Active','Blocked') DEFAULT 'Active',
    subscription_expiry DATE,
    storage_limit_mb INT
);

-- Table: Mentor
-- Stores mentor (instructor) information and specialization
CREATE TABLE Mentor (
    mentor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    specialization VARCHAR(50)
);

-- Table: Bootcamp
-- Stores bootcamp details including category, level, capacity,
-- and assigned mentor
CREATE TABLE Bootcamp (
    bootcamp_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    level ENUM('Beginner','Intermediate','Advanced'),
    capacity INT,
    mentor_id INT,
    FOREIGN KEY (mentor_id) REFERENCES Mentor(mentor_id)
);

-- Table: Enrollment
-- Tracks which learners are enrolled in which bootcamps
-- Prevents duplicate enrollments using UNIQUE constraint
CREATE TABLE Enrollment (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    learner_id INT,
    bootcamp_id INT,
    UNIQUE(learner_id, bootcamp_id),
    FOREIGN KEY (learner_id) REFERENCES Learner(learner_id),
    FOREIGN KEY (bootcamp_id) REFERENCES Bootcamp(bootcamp_id)
);

-- Table: Module
-- Stores modules belonging to each bootcamp
CREATE TABLE Module (
    module_id INT AUTO_INCREMENT PRIMARY KEY,
    bootcamp_id INT,
    title VARCHAR(100),
    FOREIGN KEY (bootcamp_id) REFERENCES Bootcamp(bootcamp_id)
);

-- Table: Progress
-- Tracks learner progress per module including completion
-- status, percentage, and skill points
CREATE TABLE Progress (
    progress_id INT AUTO_INCREMENT PRIMARY KEY,
    learner_id INT,
    module_id INT,
    completion_status ENUM('Not Started','In Progress','Completed') DEFAULT 'Not Started',
    progress_percentage INT DEFAULT 0,
    skill_points INT DEFAULT 0,
    FOREIGN KEY (learner_id) REFERENCES Learner(learner_id),
    FOREIGN KEY (module_id) REFERENCES Module(module_id)
);

-- Table: Assessment
-- Stores assessments linked to modules
CREATE TABLE Assessment (
    assessment_id INT AUTO_INCREMENT PRIMARY KEY,
    module_id INT,
    title VARCHAR(100),
    max_score INT DEFAULT 100,
    FOREIGN KEY (module_id) REFERENCES Module(module_id)
);

-- Table: AssessmentResults
-- Stores marks and skill scores obtained by learners
CREATE TABLE AssessmentResults (
    result_id INT AUTO_INCREMENT PRIMARY KEY,
    learner_id INT,
    assessment_id INT,
    marks_obtained INT,
    skill_score INT,
    FOREIGN KEY (learner_id) REFERENCES Learner(learner_id),
    FOREIGN KEY (assessment_id) REFERENCES Assessment(assessment_id)
);

-- Table: Resource
-- Stores learning resources and tracks downloads and size
CREATE TABLE Resource (
    resource_id INT AUTO_INCREMENT PRIMARY KEY,
    bootcamp_id INT,
    learner_id INT,
    resource_type ENUM('PDF','Video','Slides','Code'),
    size_mb INT,
    downloads INT DEFAULT 0,
    FOREIGN KEY (bootcamp_id) REFERENCES Bootcamp(bootcamp_id),
    FOREIGN KEY (learner_id) REFERENCES Learner(learner_id)
);

-- Table: ErrorLog
-- Logs system errors such as enrollment issues and account events
CREATE TABLE ErrorLog (
    error_id INT AUTO_INCREMENT PRIMARY KEY,
    learner_id INT,
    error_category VARCHAR(50),
    error_message TEXT,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (learner_id) REFERENCES Learner(learner_id)
);

-- Insert sample data into tables for testing purposes
INSERT INTO Learner (username, password, account_status, subscription_expiry, storage_limit_mb)
VALUES 
('alice', 'pass123', 'Active', '2026-12-31', 500),
('bob', 'pass123', 'Active', '2026-12-31', 500),
('carol', 'pass123', 'Active', '2026-12-31', 500),
('dave', 'pass123', 'Active', '2026-05-31', 500),
('eve', 'pass123', 'Blocked', '2025-12-31', 500);

INSERT INTO Mentor (name, email, specialization)
VALUES
('John Smith', 'john.smith@example.com', 'Web Development'),
('Jane Doe', 'jane.doe@example.com', 'Data Science'),
('Mike Brown', 'mike.brown@example.com', 'Mobile Development');

INSERT INTO Bootcamp (title, category, level, capacity, mentor_id)
VALUES
('Web Dev Bootcamp', 'Web', 'Beginner', 50, 1),
('Data Science Bootcamp', 'Data Science', 'Intermediate', 30, 2),
('Mobile App Bootcamp', 'Mobile', 'Beginner', 40, 3),
('Advanced Web Bootcamp', 'Web', 'Advanced', 20, 1),
('AI Bootcamp', 'Data Science', 'Advanced', 25, 2);

INSERT INTO Module (bootcamp_id, title)
VALUES
(1, 'HTML & CSS'),
(1, 'JavaScript Basics'),
(2, 'Python for Data Science'),
(2, 'Machine Learning'),
(3, 'Android Basics'),
(3, 'iOS Basics'),
(4, 'React Advanced'),
(5, 'AI Algorithms');

INSERT INTO Enrollment (learner_id, bootcamp_id)
VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 3),
(3, 2),
(3, 5),
(4, 1),
(5, 2);

INSERT INTO Assessment (module_id, title, max_score)
VALUES
(1, 'HTML Quiz', 100),
(2, 'JS Quiz', 100),
(3, 'Python Quiz', 100),
(4, 'ML Project', 100),
(5, 'Android Quiz', 100);

INSERT INTO AssessmentResults (learner_id, assessment_id, marks_obtained, skill_score)
VALUES
(1, 1, 90, 10),
(1, 3, 85, 15),
(2, 1, 70, 5),
(2, 5, 60, 8),
(3, 3, 95, 20);

INSERT INTO Resource (bootcamp_id, learner_id, resource_type, size_mb, downloads)
VALUES
(1, 1, 'PDF', 10, 5),
(2, 1, 'Video', 50, 3),
(3, 2, 'Slides', 5, 2),
(2, 3, 'Code', 20, 7),
(1, 4, 'PDF', 15, 1);

-- View: vwBlockedLearners
-- Displays learners whose accounts are blocked due to expired subscriptions
CREATE VIEW vwBlockedLearners AS
SELECT learner_id, username, subscription_expiry
FROM Learner
WHERE account_status = 'Blocked';

SELECT * FROM vwBlockedLearners;

-- View: vwTopCoders
-- Displays top 20 learners ranked by total skill score
CREATE VIEW vwTopCoders AS
SELECT l.learner_id, l.username, SUM(ar.skill_score) AS total_skill
FROM Learner l
JOIN AssessmentResults ar ON l.learner_id = ar.learner_id
GROUP BY l.learner_id, l.username
ORDER BY total_skill DESC
LIMIT 20;

SELECT * FROM vwTopCoders;

-- View: vwMostDownloadedResources
-- Displays top 20 most downloaded resources
CREATE VIEW vwMostDownloadedResources AS
SELECT resource_id, resource_type, downloads
FROM Resource
ORDER BY downloads DESC
LIMIT 20;

SELECT * FROM vwMostDownloadedResources;

-- View: vwPopularBootcamps
-- Displays top 5 bootcamps based on enrollment count
CREATE VIEW vwPopularBootcamps AS
SELECT b.bootcamp_id, b.title, COUNT(e.enrollment_id) AS total_enrollments
FROM Bootcamp b
JOIN Enrollment e ON b.bootcamp_id = e.bootcamp_id
GROUP BY b.bootcamp_id, b.title
ORDER BY total_enrollments DESC
LIMIT 5;

SELECT * FROM vwPopularBootcamps;

-- Procedure: spRegisterLearner
-- Registers a new learner and ensures username uniqueness
DELIMITER //

CREATE PROCEDURE spRegisterLearner(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_expiry DATE,
    IN p_storage INT
)
BEGIN
    -- Check if username exists
    IF EXISTS (SELECT 1 FROM Learner WHERE username = p_username) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Username already exists';
    ELSE
        INSERT INTO Learner(username, password, account_status, subscription_expiry, storage_limit_mb)
        VALUES (p_username, p_password, 'Active', p_expiry, p_storage);
    END IF;
END //

DELIMITER ;

CALL spRegisterLearner('newuser', 'pass123', '2026-12-31', 500);

-- Procedure: spRenewSubscription
-- Extends learner subscription and reactivates account
DELIMITER //

CREATE PROCEDURE spRenewSubscription(
    IN p_learner_id INT,
    IN p_days INT
)
BEGIN
    UPDATE Learner
    SET subscription_expiry = DATE_ADD(subscription_expiry, INTERVAL p_days DAY),
        account_status = 'Active'
    WHERE learner_id = p_learner_id;
END //

DELIMITER ;

CALL spRenewSubscription(5, 30);

-- Procedure: spEnrollLearner
-- Enrolls learner into bootcamp if space is available and no duplicate exists
DELIMITER //

CREATE PROCEDURE spEnrollLearner(
    IN p_learner_id INT,
    IN p_bootcamp_id INT
)
BEGIN
    DECLARE current_count INT;
    DECLARE max_capacity INT;

    -- Get current enrollment count
    SELECT COUNT(*) INTO current_count
    FROM Enrollment
    WHERE bootcamp_id = p_bootcamp_id;

    -- Get capacity
    SELECT capacity INTO max_capacity
    FROM Bootcamp
    WHERE bootcamp_id = p_bootcamp_id;

    -- Check duplicate
    IF EXISTS (
        SELECT 1 FROM Enrollment 
        WHERE learner_id = p_learner_id AND bootcamp_id = p_bootcamp_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Already enrolled';

    -- Check capacity
    ELSEIF current_count >= max_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bootcamp is full';

    ELSE
        INSERT INTO Enrollment(learner_id, bootcamp_id)
        VALUES (p_learner_id, p_bootcamp_id);
    END IF;
END //

DELIMITER ;

CALL spEnrollLearner(1, 1);

-- Procedure: spAddResource
-- Adds resource for learner while ensuring storage limit is not exceeded
DELIMITER //

CREATE PROCEDURE spAddResource(
    IN p_bootcamp_id INT,
    IN p_learner_id INT,
    IN p_type VARCHAR(20),
    IN p_size INT
)
BEGIN
    DECLARE total_used INT;
    DECLARE max_storage INT;

    -- Calculate used storage
    SELECT IFNULL(SUM(size_mb),0) INTO total_used
    FROM Resource
    WHERE learner_id = p_learner_id;

    -- Get limit
    SELECT storage_limit_mb INTO max_storage
    FROM Learner
    WHERE learner_id = p_learner_id;

    IF total_used + p_size > max_storage THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Storage limit exceeded';
    ELSE
        INSERT INTO Resource(bootcamp_id, learner_id, resource_type, size_mb)
        VALUES (p_bootcamp_id, p_learner_id, p_type, p_size);
    END IF;
END //

DELIMITER ;

CALL spAddResource(1, 1, 'PDF', 50);

-- Procedure: spSendNotice
-- Displays remaining subscription days for each learner
DELIMITER //

CREATE PROCEDURE spSendNotice()
BEGIN
    SELECT learner_id, username,
           DATEDIFF(subscription_expiry, CURDATE()) AS days_remaining
    FROM Learner;
END //

DELIMITER ;

CALL spSendNotice();

-- Trigger: tr_BlockExpiredLearner
-- Automatically blocks learner accounts if subscription has expired
DELIMITER //

CREATE TRIGGER tr_BlockExpiredLearner
BEFORE UPDATE ON Learner
FOR EACH ROW
BEGIN
    IF NEW.subscription_expiry < CURDATE() THEN
        SET NEW.account_status = 'Blocked';
    END IF;
END //

DELIMITER ;

UPDATE Learner
SET subscription_expiry = '2020-01-01'
WHERE learner_id = 1;

SELECT * FROM Learner;

-- Trigger: tr_LogEnrollment
-- Logs an error if duplicate enrollment is attempted
DELIMITER //

CREATE TRIGGER tr_LogEnrollment
AFTER INSERT ON Enrollment
FOR EACH ROW
BEGIN
    DECLARE countEnroll INT;

    SELECT COUNT(*) INTO countEnroll
    FROM Enrollment
    WHERE learner_id = NEW.learner_id
    AND bootcamp_id = NEW.bootcamp_id;

    IF countEnroll > 1 THEN
        INSERT INTO ErrorLog(learner_id, error_category, error_message)
        VALUES (NEW.learner_id, 'Enrollment Error', 'Duplicate enrollment detected');
    END IF;
END //

DELIMITER ;

INSERT INTO Enrollment (learner_id, bootcamp_id)
VALUES (1,1);

SELECT * FROM ErrorLog;

-- Trigger: tr_LogBlockedAccess
-- Logs an event when a learner account is blocked
DELIMITER //

CREATE TRIGGER tr_LogBlockedAccess
AFTER UPDATE ON Learner
FOR EACH ROW
BEGIN
    IF NEW.account_status = 'Blocked' THEN
        INSERT INTO ErrorLog(learner_id, error_category, error_message)
        VALUES (NEW.learner_id, 'Account', 'Learner account blocked');
    END IF;
END //

DELIMITER ;

-- Index: Improves search performance on username
CREATE INDEX idx_username ON Learner(username);

-- Index: Speeds up bootcamp title searches
CREATE INDEX idx_bootcamp_title ON Bootcamp(title);

-- Index: Optimizes enrollment lookups
CREATE INDEX idx_enrollment_lookup 
ON Enrollment(learner_id, bootcamp_id);

SHOW INDEX FROM Learner;
