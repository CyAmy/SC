/* ============================================================
   选课系统 数据库设计实训（11 张表版）
   02 初始化演示数据
   前置：已执行 01（库 XK_SelectCourse 已建好）
   学期约定：T0 < T1 < T2 < T3，char(2) 字符串序即时间序
   ============================================================ */
USE XK_SelectCourse;
GO
SET NOCOUNT ON;
GO

/* ---------- 1. 学院 / 系 / 专业 / 行政班 ---------- */
INSERT INTO dbo.College (college_no, college_name) VALUES (N'COL01', N'计算机学院');
GO
INSERT INTO dbo.Department (dept_no, dept_name, college_no) VALUES (N'DEP01', N'计算机科学系', N'COL01');
GO
INSERT INTO dbo.Major (major_no, major_name, major_type, study_year, dept_no)
VALUES (N'MAJ01', N'计算机科学与技术', N'理工', 4, N'DEP01');
GO
INSERT INTO dbo.AdminClass (class_id, class_name, major_no) VALUES (N'CLS01', N'计科25-1班', N'MAJ01');
GO

/* ---------- 2. 教师：T01 王老师、T02 李老师、T03 陈老师 ---------- */
INSERT INTO dbo.Teacher (teacher_no, t_name, title, birthday, dept_no) VALUES
 (N'T01', N'王老师', N'教授',   '1978-05-12', N'DEP01'),
 (N'T02', N'李老师', N'副教授', '1986-09-03', N'DEP01'),
 (N'T03', N'陈老师', N'讲师',   '1972-01-25', N'DEP01');
GO

/* ---------- 3. 学生：S01–S06 ---------- */
INSERT INTO dbo.Student (student_no, s_name, gender, birthday, class_id, major_no) VALUES
 (N'S01', N'张明', N'男', '2006-03-05', N'CLS01', N'MAJ01'),
 (N'S02', N'李静', N'女', '2006-07-11', N'CLS01', N'MAJ01'),
 (N'S03', N'王强', N'男', '2005-11-20', N'CLS01', N'MAJ01'),
 (N'S04', N'赵敏', N'女', '2006-02-14', N'CLS01', N'MAJ01'),
 (N'S05', N'陈磊', N'男', '2005-09-02', N'CLS01', N'MAJ01'),
 (N'S06', N'周雪', N'女', '2006-05-18', N'CLS01', N'MAJ01');
GO

/* ---------- 4. 课程：C01–C04 为演示课；A/B/C/D 为先修检查用课 ---------- */
INSERT INTO dbo.Course (course_no, course_name, credit) VALUES
 (N'C01', N'数据库原理',         4.0),
 (N'C02', N'数据结构',           4.0),
 (N'C03', N'操作系统',           3.0),
 (N'C04', N'计算机网络',         3.0),
 (N'A',   N'课程A（综合设计）',   3.0),
 (N'B',   N'课程B（数据库基础）', 3.0),
 (N'C',   N'课程C（程序设计）',   3.0),
 (N'D',   N'课程D（离散数学）',   3.0);
GO

/* ---------- 5. 先修关系：A 要求 B、D ---------- */
INSERT INTO dbo.Prerequisite (course_no, prereq_no) VALUES (N'A', N'B'), (N'A', N'D');
GO

/* ---------- 6. 教室：A101 / A102 各 5 座，B203 3 座 ---------- */
INSERT INTO dbo.Classroom (room_no, building, seat_cnt) VALUES
 (N'A101', N'教学楼A', 5),
 (N'A102', N'教学楼A', 5),
 (N'B203', N'教学楼B', 3);
GO

/* ---------- 7. 教学班 ----------
   J01：演示主班（T2、C01、王老师、A101、第 1–8 周、周二 1–2 节、4 人）
   P01/P02/P03：S04 的历史学期课程（T0 课程C、T1 课程B、T1 课程D）
   ------------------------------------------------------------ */
INSERT INTO dbo.TeachingClass
 (tc_no, course_no, teacher_no, room_no, semester, week_day,
  start_week, end_week, start_section, end_section, max_student) VALUES
 (N'J01', N'C01', N'T01', N'A101', N'T2', 2, 1,  8, 1, 2, 4),
 (N'P01', N'C',   N'T02', N'A101', N'T0', 4, 1, 16, 3, 4, 5),
 (N'P02', N'B',   N'T01', N'A102', N'T1', 3, 1, 16, 1, 2, 5),
 (N'P03', N'D',   N'T02', N'B203', N'T1', 4, 1, 16, 1, 2, 3);
GO

/* ---------- 8. 选课记录：S01 已选 J01；S04 已通过 课程C(T0,85)、课程B(T1,78)，尚无 课程D 记录 ---------- */
INSERT INTO dbo.Enrollment (student_no, tc_no, select_time, score) VALUES
 (N'S01', N'J01', '2026-12-29 09:35:00', NULL),
 (N'S04', N'P01', '2025-09-10 10:00:00', 85),
 (N'S04', N'P02', '2026-03-05 10:00:00', 78);
GO

/* ---------- 9. 初始化自检 ---------- */
PRINT N'--- 表行数 ---';
SELECT N'College' AS 表名, COUNT(*) AS 行数 FROM dbo.College
UNION ALL SELECT N'Department',    COUNT(*) FROM dbo.Department
UNION ALL SELECT N'Major',         COUNT(*) FROM dbo.Major
UNION ALL SELECT N'AdminClass',    COUNT(*) FROM dbo.AdminClass
UNION ALL SELECT N'Teacher',       COUNT(*) FROM dbo.Teacher
UNION ALL SELECT N'Student',       COUNT(*) FROM dbo.Student
UNION ALL SELECT N'Course',        COUNT(*) FROM dbo.Course
UNION ALL SELECT N'Prerequisite',  COUNT(*) FROM dbo.Prerequisite
UNION ALL SELECT N'Classroom',     COUNT(*) FROM dbo.Classroom
UNION ALL SELECT N'TeachingClass', COUNT(*) FROM dbo.TeachingClass
UNION ALL SELECT N'Enrollment',    COUNT(*) FROM dbo.Enrollment;

PRINT N'--- 教学班余量 ---';
SELECT tc_no, course_name, semester, week_day, start_section, end_section,
       max_student, enrolled, remaining
FROM dbo.v_ClassQuota
ORDER BY semester, tc_no;
GO
-- （注：内容由AI生成）
