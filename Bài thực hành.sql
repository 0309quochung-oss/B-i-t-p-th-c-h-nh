
CREATE DATABASE QLSinhVien;
USE QLSinhVien;


CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50)
);

CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    
    FOREIGN KEY (DeptID) 
    ,REFERENCES Department(DeptID)
);

CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2),

    PRIMARY KEY (StudentID, CourseID),

    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);



INSERT INTO Department VALUES
('D001', 'Information Technology'),
('D002', 'Business');

INSERT INTO Student VALUES
('S00001', 'Nguyen Van A', 'Male', '2004-05-10', 'D001'),
('S00002', 'Tran Thi B', 'Female', '2004-08-20', 'D001'),
('S00003', 'Le Van C', 'Male', '2003-12-01', 'D002');

INSERT INTO Course VALUES
('C00001', 'Database Systems', 3),
('C00002', 'Programming', 4);

INSERT INTO Enrollment VALUES
('S00001', 'C00001', 8.5),
('S00002', 'C00001', 9.0),
('S00003', 'C00001', 7.5);





CREATE VIEW ViewStudentBasic AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName
FROM Student s
JOIN Department d
ON s.DeptID = d.DeptID;


SELECT * FROM ViewStudentBasic;


CREATE INDEX idxFullName
ON Student(FullName);




DELIMITER $$

CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        s.Gender,
        d.DeptName
    FROM Student s
    JOIN Department d
    ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END $$

DELIMITER ;

-- Gọi Procedure
CALL GetStudentsIT();


CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
ON d.DeptID = s.DeptID
GROUP BY d.DeptName;




SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents = (
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);



DELIMITER $$

CREATE PROCEDURE GetTopScoreStudent(
    IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        e.Score
    FROM Enrollment e
    JOIN Student s
    ON e.StudentID = s.StudentID
    WHERE e.CourseID = varCourseID
    AND e.Score = (
        SELECT MAX(Score)
        FROM Enrollment
        WHERE CourseID = varCourseID
    );
END $$

DELIMITER ;




CALL GetTopScoreStudent('C00001');




CREATE VIEW ViewITEnrollmentDB AS
SELECT 
    e.StudentID,
    s.FullName,
    d.DeptName,
    e.CourseID,
    e.Score
FROM Enrollment e
JOIN Student s
ON e.StudentID = s.StudentID
JOIN Department d
ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
AND e.CourseID = 'C00001'
WITH CHECK OPTION;




DELIMITER $$

CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN

    -- Nếu điểm > 10 thì gán = 10
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    -- Cập nhật thông qua VIEW
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;

END $$

DELIMITER ;




SET @newScore = 11;

CALL UpdateScoreITDB('S00001', @newScore);

-- Xem lại điểm sau khi cập nhật
SELECT @newScore;

-- Kiểm tra dữ liệu trong VIEW
SELECT * FROM ViewITEnrollmentDB;