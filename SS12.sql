CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE department (
    DeptID CHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE student (
    StudentID CHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID CHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE course (
    CourseID CHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE enrollment (
    StudentID CHAR(6),
    CourseID CHAR(6),
    Score FLOAT,
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);
INSERT INTO department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO course VALUES
('C00001','Database Systems',3),
('C00002','C Programming',3),
('C00003','Microeconomics',2),
('C00004','Financial Accounting',3);

INSERT INTO enrollment VALUES
('S00001','C00001',8.5),
('S00001','C00002',7.0),
('S00002','C00001',6.5),
('S00003','C00003',7.5),
('S00004','C00004',8.0),
('S00005','C00001',9.0),
('S00006','C00003',6.0),
('S00007','C00004',7.0),
('S00008','C00001',5.5),
('S00008','C00002',6.5);

-- Phần A
-- câu 1 
create view View_StudentBasic as 
select s.StudentID, s.FullName, d.DeptName from student s
join department d on s.DeptID = d.DeptID;

select * from view_studentbasic;
-- câu 2 
create index idx_student_fullname on student(FullName);
-- câu 3
delimiter $$
create procedure GetStudentsIT()
begin 
select s.StudentID, s.FullName, s.Gender, s.BirthDate, d.DeptName from student s
join department d on c.DeptID = d.DeptID
where d.DeptName = 'Information Technology';
end $$
delimiter ;

call GetStudentsIT ();
-- Phần B
-- câu 4
-- a
CREATE VIEW View_StudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM department d
LEFT JOIN student s ON d.DeptID = s.DeptID
GROUP BY d.DeptName;
-- b
SELECT *
FROM View_StudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

-- câu 5
DELIMITER $$

CREATE PROCEDURE GetTopScoreStudent(IN p_CourseID CHAR(6))
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        c.CourseName,
        e.Score
    FROM enrollment e
    JOIN student s ON e.StudentID = s.StudentID
    JOIN course c ON e.CourseID = c.CourseID
    WHERE e.CourseID = p_CourseID
      AND e.Score = (
            SELECT MAX(Score)
            FROM enrollment
            WHERE CourseID = p_CourseID
      );
END$$

DELIMITER ;
call GetTopScoreStudent('C00001');
-- Phần C
-- câu 6 
-- a
create view View_IT_Enrollment_DB as
select e.StudentID, e.CourseID, e.Score from enrollment e
join student s on e.StudentID = s.StudentID
where s.DeptID = 'IT' and e.CourseID = 'C00001'
with check option;
-- b
DELIMITER $$

create procedure UpdateScore_IT_DB(
    IN p_StudentID CHAR(6),
    INOUT p_NewScore FLOAT
)
BEGIN
    -- Nếu điểm > 10 thì gán lại = 10
    IF p_NewScore > 10 THEN
        SET p_NewScore = 10;
    END IF;

    -- Cập nhật thông qua VIEW
    UPDATE View_IT_Enrollment_DB
    SET Score = p_NewScore
    WHERE StudentID = p_StudentID;
END$$

DELIMITER ;

SET @newScore = 12;
CALL UpdateScore_IT_DB('S00001', @newScore);
SELECT @newScore AS UpdatedScore;
 


