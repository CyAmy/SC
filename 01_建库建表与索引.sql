/* ============================================================
   选课系统 数据库设计实训（11 张表版）
   01 建库、建表、索引、函数、触发器
   环境：SQL Server 2022 / SSMS 19+
   数据库：XK_SelectCourse
   执行顺序：01 → 02 → 03 → 04 → 05
   ============================================================ */
USE master;
GO
IF DB_ID(N'XK_SelectCourse') IS NOT NULL
BEGIN
    ALTER DATABASE XK_SelectCourse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE XK_SelectCourse;
END
GO
CREATE DATABASE XK_SelectCourse COLLATE Chinese_PRC_CI_AS;
GO
ALTER DATABASE XK_SelectCourse SET RECOVERY SIMPLE;
GO
USE XK_SelectCourse;
GO

/* ---------- 1. 学籍侧：学院 / 系 / 专业 / 行政班 ---------- */
CREATE TABLE dbo.College
(
    college_no   varchar(20)  NOT NULL CONSTRAINT PK_College PRIMARY KEY,
    college_name nvarchar(50) NOT NULL CONSTRAINT UQ_College_Name UNIQUE
);
GO

CREATE TABLE dbo.Department
(
    dept_no    varchar(20)  NOT NULL CONSTRAINT PK_Department PRIMARY KEY,
    dept_name  nvarchar(50) NOT NULL,
    college_no varchar(20)  NOT NULL,
    CONSTRAINT FK_Dept_College FOREIGN KEY (college_no) REFERENCES dbo.College (college_no)
);
GO

CREATE TABLE dbo.Major
(
    major_no   varchar(20)  NOT NULL CONSTRAINT PK_Major PRIMARY KEY,
    major_name nvarchar(50) NOT NULL,
    major_type nvarchar(20) NULL,
    study_year tinyint      NULL CONSTRAINT CK_Major_Year CHECK (study_year > 0 AND study_year <= 8),
    dept_no    varchar(20)  NOT NULL,
    CONSTRAINT FK_Major_Dept FOREIGN KEY (dept_no) REFERENCES dbo.Department (dept_no)
);
GO

CREATE TABLE dbo.AdminClass
(
    class_id   varchar(20)  NOT NULL CONSTRAINT PK_AdminClass PRIMARY KEY,
    class_name nvarchar(40) NOT NULL,
    major_no   varchar(20)  NOT NULL,
    CONSTRAINT FK_AdminClass_Major FOREIGN KEY (major_no) REFERENCES dbo.Major (major_no)
);
GO

/* ---------- 2. 教师、学生 ---------- */
CREATE TABLE dbo.Teacher
(
    teacher_no varchar(20)  NOT NULL CONSTRAINT PK_Teacher PRIMARY KEY,
    t_name     nvarchar(20) NOT NULL,
    title      nvarchar(20) NULL,
    birthday   date         NULL,
    dept_no    varchar(20)  NOT NULL,
    CONSTRAINT FK_Teacher_Dept FOREIGN KEY (dept_no) REFERENCES dbo.Department (dept_no)
);
GO

CREATE TABLE dbo.Student
(
    student_no varchar(20)  NOT NULL CONSTRAINT PK_Student PRIMARY KEY,
    s_name     nvarchar(20) NOT NULL,
    gender     nchar(1)     NULL CONSTRAINT CK_Student_Gender CHECK (gender IN (N'男', N'女')),
    birthday   date         NULL,
    class_id   varchar(20)  NOT NULL,
    major_no   varchar(20)  NOT NULL,
    CONSTRAINT FK_Student_Class FOREIGN KEY (class_id) REFERENCES dbo.AdminClass (class_id),
    CONSTRAINT FK_Student_Major FOREIGN KEY (major_no) REFERENCES dbo.Major (major_no)
);
GO

/* ---------- 3. 课程、先修课程 ---------- */
CREATE TABLE dbo.Course
(
    course_no   varchar(20)  NOT NULL CONSTRAINT PK_Course PRIMARY KEY,
    course_name nvarchar(50) NOT NULL CONSTRAINT UQ_Course_Name UNIQUE,
    credit      decimal(3,1) NOT NULL CONSTRAINT CK_Course_Credit CHECK (credit > 0 AND credit <= 10)
);
GO

CREATE TABLE dbo.Prerequisite
(
    course_no varchar(20) NOT NULL,
    prereq_no varchar(20) NOT NULL,
    CONSTRAINT PK_Prerequisite PRIMARY KEY (course_no, prereq_no),
    CONSTRAINT FK_Prereq_Course FOREIGN KEY (course_no) REFERENCES dbo.Course (course_no),
    CONSTRAINT FK_Prereq_Pre    FOREIGN KEY (prereq_no) REFERENCES dbo.Course (course_no),
    CONSTRAINT CK_Prereq_Self   CHECK (course_no <> prereq_no)
);
GO

/* ---------- 4. 教室、教学班 ---------- */
CREATE TABLE dbo.Classroom
(
    room_no  varchar(20) NOT NULL CONSTRAINT PK_Classroom PRIMARY KEY,
    building nvarchar(20) NULL,
    seat_cnt int         NOT NULL CONSTRAINT CK_Classroom_Seats CHECK (seat_cnt > 0)
);
GO

CREATE TABLE dbo.TeachingClass
(
    tc_no         varchar(20) NOT NULL CONSTRAINT PK_TeachingClass PRIMARY KEY,
    course_no     varchar(20) NOT NULL,
    teacher_no    varchar(20) NOT NULL,
    room_no       varchar(20) NOT NULL,
    semester      char(2)     NOT NULL,   -- T0/T1/T2/T3，字符串序即时间序
    week_day      tinyint     NOT NULL,   -- 1 周一 … 7 周日
    start_week    tinyint     NOT NULL,
    end_week      tinyint     NOT NULL,
    start_section tinyint     NOT NULL,
    end_section   tinyint     NOT NULL,
    max_student   int         NOT NULL,   -- 人数上限
    CONSTRAINT FK_TC_Course  FOREIGN KEY (course_no)  REFERENCES dbo.Course (course_no),
    CONSTRAINT FK_TC_Teacher FOREIGN KEY (teacher_no) REFERENCES dbo.Teacher (teacher_no),
    CONSTRAINT FK_TC_Room    FOREIGN KEY (room_no)    REFERENCES dbo.Classroom (room_no),
    CONSTRAINT CK_TC_Semester CHECK (semester LIKE 'T[0-9]'),
    CONSTRAINT CK_TC_Weekday  CHECK (week_day BETWEEN 1 AND 7),
    CONSTRAINT CK_TC_Week     CHECK (start_week BETWEEN 1 AND 20 AND end_week BETWEEN 1 AND 20
                                     AND start_week <= end_week),
    CONSTRAINT CK_TC_Section  CHECK (start_section BETWEEN 1 AND 12 AND end_section BETWEEN 1 AND 12
                                     AND start_section <= end_section),
    CONSTRAINT CK_TC_Capacity CHECK (max_student > 0)
);
GO

/* ---------- 5. 选课记录（成绩随选课记录；drop_time 非空即已退课） ---------- */
CREATE TABLE dbo.Enrollment
(
    student_no  varchar(20) NOT NULL,
    tc_no       varchar(20) NOT NULL,
    select_time datetime    NOT NULL CONSTRAINT DF_Enroll_Time DEFAULT (GETDATE()),
    drop_time   datetime    NULL,
    score       int         NULL CONSTRAINT CK_Enroll_Score CHECK (score BETWEEN 0 AND 100),
    CONSTRAINT PK_Enrollment     PRIMARY KEY (student_no, tc_no),
    CONSTRAINT FK_Enroll_Student FOREIGN KEY (student_no) REFERENCES dbo.Student (student_no),
    CONSTRAINT FK_Enroll_TC      FOREIGN KEY (tc_no)      REFERENCES dbo.TeachingClass (tc_no)
);
GO

/* ---------- 6. 索引 ---------- */
CREATE INDEX IX_TC_Semester_Weekday ON dbo.TeachingClass (semester, week_day)
    INCLUDE (room_no, teacher_no, start_week, end_week, start_section, end_section);
CREATE INDEX IX_TC_Teacher ON dbo.TeachingClass (teacher_no, semester);
CREATE INDEX IX_TC_Room    ON dbo.TeachingClass (room_no, semester);
CREATE INDEX IX_TC_Course  ON dbo.TeachingClass (course_no, semester);
CREATE INDEX IX_Enroll_TC  ON dbo.Enrollment (tc_no) INCLUDE (drop_time, score);
CREATE INDEX IX_Enroll_Stu ON dbo.Enrollment (student_no) INCLUDE (drop_time, score);
CREATE INDEX IX_Prereq_Pre ON dbo.Prerequisite (prereq_no);
GO

/* ---------- 7. 时间重叠判断函数 ---------- */
CREATE FUNCTION dbo.fn_TimeOverlap
(
    @w1s tinyint, @w1e tinyint, @d1 tinyint, @s1 tinyint, @e1 tinyint,
    @w2s tinyint, @w2e tinyint, @d2 tinyint, @s2 tinyint, @e2 tinyint
)
RETURNS bit
AS
BEGIN
    DECLARE @ret bit = 0;
    IF @d1 = @d2
       AND NOT (@w1e < @w2s OR @w2e < @w1s)
       AND NOT (@e1 < @s2 OR @e2 < @s1)
        SET @ret = 1;
    RETURN @ret;
END;
GO

/* ---------- 8. 触发器 ---------- */

/* 8.1 开班：教室时间冲突 */
CREATE TRIGGER dbo.trg_TC_RoomConflict
ON dbo.TeachingClass
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tc
                 ON tc.room_no = i.room_no
                AND tc.semester = i.semester
                AND tc.tc_no <> i.tc_no
               WHERE dbo.fn_TimeOverlap(i.start_week, i.end_week, i.week_day, i.start_section, i.end_section,
                                        tc.start_week, tc.end_week, tc.week_day, tc.start_section, tc.end_section) = 1)
    BEGIN
        ;THROW 50010, N'【开班拒绝】该教室在同学期、同星期的周次与节次上已有其他教学班。', 1;
    END;
END;
GO

/* 8.2 开班：教师时间冲突 */
CREATE TRIGGER dbo.trg_TC_TeacherConflict
ON dbo.TeachingClass
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tc
                 ON tc.teacher_no = i.teacher_no
                AND tc.semester = i.semester
                AND tc.tc_no <> i.tc_no
               WHERE dbo.fn_TimeOverlap(i.start_week, i.end_week, i.week_day, i.start_section, i.end_section,
                                        tc.start_week, tc.end_week, tc.week_day, tc.start_section, tc.end_section) = 1)
    BEGIN
        ;THROW 50011, N'【开班拒绝】该教师在同学期、同星期的周次与节次上已有其他教学班。', 1;
    END;
END;
GO

/* 8.3 开班：人数上限不得超过教室座位数 */
CREATE TRIGGER dbo.trg_TC_RoomCapacity
ON dbo.TeachingClass
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.Classroom r ON r.room_no = i.room_no
               WHERE i.max_student > r.seat_cnt)
    BEGIN
        ;THROW 50012, N'【开班拒绝】人数上限超过该教室座位数。', 1;
    END;
END;
GO

/* 8.4 选课：满班 / 同课跨班 / 学生时间冲突 */
CREATE TRIGGER dbo.trg_Enroll_Check
ON dbo.Enrollment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    /* 满班：有效人数 > 上限才拒绝，等于上限即为最后一席 */
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tc ON tc.tc_no = i.tc_no
               WHERE (SELECT COUNT(*) FROM dbo.Enrollment e
                      WHERE e.tc_no = i.tc_no AND e.drop_time IS NULL) > tc.max_student)
    BEGIN
        ;THROW 50021, N'【选课拒绝】该教学班有效选课人数已达人数上限。', 1;
    END;

    /* 同课跨班：同学期已选同一课程的其他教学班 */
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tNew ON tNew.tc_no = i.tc_no
               WHERE EXISTS (SELECT 1
                             FROM dbo.Enrollment e
                             JOIN dbo.TeachingClass tOld ON tOld.tc_no = e.tc_no
                             WHERE e.student_no = i.student_no
                               AND e.drop_time IS NULL
                               AND e.tc_no <> i.tc_no
                               AND tOld.semester = tNew.semester
                               AND tOld.course_no = tNew.course_no))
    BEGIN
        ;THROW 50022, N'【选课拒绝】本学期已选该课程的其他教学班。', 1;
    END;

    /* 学生时间冲突 */
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tNew ON tNew.tc_no = i.tc_no
               WHERE EXISTS (SELECT 1
                             FROM dbo.Enrollment e
                             JOIN dbo.TeachingClass tOld ON tOld.tc_no = e.tc_no
                             WHERE e.student_no = i.student_no
                               AND e.drop_time IS NULL
                               AND e.tc_no <> i.tc_no
                               AND dbo.fn_TimeOverlap(tNew.start_week, tNew.end_week, tNew.week_day,
                                                      tNew.start_section, tNew.end_section,
                                                      tOld.start_week, tOld.end_week, tOld.week_day,
                                                      tOld.start_section, tOld.end_section) = 1))
    BEGIN
        ;THROW 50023, N'【选课拒绝】与该生本学期已选教学班的上课时间冲突。', 1;
    END;
END;
GO

/* 8.5 选课：先修课程须在更早学期修读且成绩 >= 60 */
CREATE TRIGGER dbo.trg_Enroll_Prereq
ON dbo.Enrollment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN dbo.TeachingClass tc ON tc.tc_no = i.tc_no
               JOIN dbo.Prerequisite p ON p.course_no = tc.course_no
               WHERE NOT EXISTS (SELECT 1
                                 FROM dbo.Enrollment e
                                 JOIN dbo.TeachingClass tPre ON tPre.tc_no = e.tc_no
                                 WHERE e.student_no = i.student_no
                                   AND e.drop_time IS NULL
                                   AND tPre.course_no = p.prereq_no
                                   AND e.score >= 60
                                   AND tPre.semester < tc.semester))
    BEGIN
        ;THROW 50024, N'【选课拒绝】先修课程未修读、成绩未达 60 分，或先修课不在更早学期修读。', 1;
    END;
END;
GO

/* ---------- 9. 视图 ---------- */
CREATE VIEW dbo.v_ClassQuota
AS
SELECT tc.tc_no, tc.course_no, c.course_name, tc.teacher_no, t.t_name,
       tc.room_no, tc.semester, tc.week_day, tc.start_section, tc.end_section,
       tc.start_week, tc.end_week, tc.max_student,
       (SELECT COUNT(*) FROM dbo.Enrollment e
        WHERE e.tc_no = tc.tc_no AND e.drop_time IS NULL) AS enrolled,
       tc.max_student - (SELECT COUNT(*) FROM dbo.Enrollment e
                         WHERE e.tc_no = tc.tc_no AND e.drop_time IS NULL) AS remaining
FROM dbo.TeachingClass tc
JOIN dbo.Course  c ON c.course_no  = tc.course_no
JOIN dbo.Teacher t ON t.teacher_no = tc.teacher_no;
GO

CREATE VIEW dbo.v_ClassRoster
AS
SELECT tc.tc_no, tc.course_no, tc.semester, e.student_no, s.s_name,
       CASE WHEN e.drop_time IS NULL THEN N'有效' ELSE N'已退' END AS 状态,
       e.select_time, e.drop_time, e.score
FROM dbo.TeachingClass tc
JOIN dbo.Enrollment e ON e.tc_no = tc.tc_no
JOIN dbo.Student s    ON s.student_no = e.student_no;
GO

CREATE VIEW dbo.v_StudentTimetable
AS
SELECT e.student_no, s.s_name, tc.semester, tc.course_no, c.course_name, tc.tc_no,
       tc.week_day, tc.start_section, tc.end_section, tc.start_week, tc.end_week, tc.room_no,
       CASE WHEN e.drop_time IS NULL THEN N'有效' ELSE N'已退' END AS 状态
FROM dbo.Enrollment e
JOIN dbo.Student s       ON s.student_no = e.student_no
JOIN dbo.TeachingClass tc ON tc.tc_no = e.tc_no
JOIN dbo.Course c        ON c.course_no = tc.course_no;
GO

/* ---------- 10. 错误号对照 ----------
   50010 教室冲突   50011 教师冲突   50012 教室容量
   50021 满班       50022 同课跨班   50023 学生时间冲突   50024 先修不合格
   2627  主码重复    547  外码/CHECK 违背   515  非空列写入 NULL
   ---------------------------------------------------------- */
-- （注：内容由AI生成）
