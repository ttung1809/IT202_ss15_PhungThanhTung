CREATE DATABASE StudentManagement;
USE StudentManagement;

-- Bảng sinh viên
CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

-- Bảng môn học
CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

-- Bảng điểm
CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK(score BETWEEN 0 AND 10),

    PRIMARY KEY(student_id, subject_id),

    FOREIGN KEY(student_id)
        REFERENCES students(student_id),

    FOREIGN KEY(subject_id)
        REFERENCES subjects(subject_id)
);

-- Bảng log sửa điểm
CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(student_id)
        REFERENCES students(student_id)
);

-- 2. THÊM DỮ LIỆU MẪU
INSERT INTO students(student_id, full_name, total_debt)
VALUES
('SV01', 'Nguyen Van A', 7000000),
('SV02', 'Tran Thi B', 3000000);

INSERT INTO subjects(subject_id, subject_name, credits)
VALUES
('MH01', 'Database', 3),
('MH02', 'Java', 4),
('MH03', 'HTML CSS', 2);

INSERT INTO grades(student_id, subject_id, score)
VALUES
('SV01', 'MH01', 3.5),
('SV01', 'MH02', 8),
('SV02', 'MH01', 6);

-- 3. CÂU 1
-- Trigger kiểm tra score
DELIMITER $$

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN

    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    END IF;

    IF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;

END $$

DELIMITER ;

-- TEST
INSERT INTO grades(student_id, subject_id, score)
VALUES ('SV02', 'MH02', -5);

INSERT INTO grades(student_id, subject_id, score)
VALUES ('SV02', 'MH03', 15);

SELECT * FROM grades;

-- 4. CÂU 2
-- Transaction thêm sinh viên

START TRANSACTION;

INSERT INTO students(student_id, full_name)
VALUES ('SV03', 'Ha Bich Ngoc');

UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV03';

COMMIT;

SELECT * FROM students;

-- 5. CÂU 3
-- Trigger log sửa điểm

DELIMITER $$

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN

    INSERT INTO grade_log(
        student_id,
        old_score,
        new_score,
        change_date
    )
    VALUES(
        OLD.student_id,
        OLD.score,
        NEW.score,
        NOW()
    );

END $$

DELIMITER ;

-- TEST
UPDATE grades
SET score = 9
WHERE student_id = 'SV01'
AND subject_id = 'MH01';

SELECT * FROM grade_log;

-- 6. CÂU 4
-- Stored Procedure đóng học phí

DELIMITER $$

CREATE PROCEDURE sp_pay_tuition()
BEGIN

    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    IF (
        SELECT total_debt
        FROM students
        WHERE student_id = 'SV01'
    ) < 0 THEN

        ROLLBACK;

    ELSE

        COMMIT;

    END IF;

END $$

DELIMITER ;

-- GỌI PROCEDURE
CALL sp_pay_tuition();

SELECT * FROM students;

-- 7. CÂU 5
-- Trigger chặn sửa điểm

DELIMITER $$

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN

    IF OLD.score >= 4.0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 
        'Sinh vien da qua mon, khong duoc sua diem';

    END IF;

END $$

DELIMITER ;

-- TEST
UPDATE grades
SET score = 10
WHERE student_id = 'SV01'
AND subject_id = 'MH02';

-- 8. KIỂM TRA DỮ LIỆU

SELECT * FROM students;

SELECT * FROM subjects;

SELECT * FROM grades;

SELECT * FROM grade_log;