/* ============================================================
   选课系统 数据库设计实训（11 张表版）
   04 验收测试：基本约束（上午）+ 开班与选退课、先修（01–11）
   前置：已执行 01、02、03
   用法：SSMS 整段执行，消息页每项给出“实测：拒绝 → 错误号与提示”或“实测：成功”，
        按顺序抄入验收表“实测结果”栏。
   重跑：重新执行 01（含重建库）→ 02 → 03 → 04 → 05
   ============================================================ */
USE XK_SelectCourse;
GO
SET NOCOUNT ON;
GO

PRINT N'';
PRINT N'========== 四、基本约束测试 ==========';

/* A1 主码：用已有学号新增学生 */
PRINT N'[主码] 用已有学号 S01 新增一名学生';
BEGIN TRY
    INSERT INTO dbo.Student (student_no, s_name, gender, birthday, class_id, major_no)
    VALUES (N'S01', N'重复学生', N'男', '2006-01-01', N'CLS01', N'MAJ01');
    PRINT N'实测：插入成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A2 外码：不存在的课程号 / 教师号 / 教室号各试一次 */
PRINT N'[外码] 建班时分别使用不存在的课程号、教师号、教室号';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JX1', 'X99', 'T01', 'A101', 'T2', 6, 1, 16, 5, 6, 3;
    PRINT N'实测-课程号：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-课程号：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddClass 'JX2', 'C01', 'X99', 'A101', 'T2', 6, 1, 16, 5, 6, 3;
    PRINT N'实测-教师号：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-教师号：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddClass 'JX3', 'C01', 'T01', 'X99', 'T2', 6, 1, 16, 5, 6, 3;
    PRINT N'实测-教室号：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-教室号：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A3 选课外码：不存在的学号 / 教学班号 */
PRINT N'[选课外码] 分别用不存在的学号、教学班号新增选课记录';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S99', 'J01';
    PRINT N'实测-学号：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-学号：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S02', 'J99';
    PRINT N'实测-教学班号：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-教学班号：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A4 先修外码：两列分别引用不存在的课程 */
PRINT N'[先修外码] 课程号、先修课程号各引用一次不存在的课程';
BEGIN TRY
    INSERT INTO dbo.Prerequisite (course_no, prereq_no) VALUES (N'A', N'ZZ');
    PRINT N'实测-先修列：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-先修列：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    INSERT INTO dbo.Prerequisite (course_no, prereq_no) VALUES (N'ZZ', N'B');
    PRINT N'实测-主列：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-主列：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A5 非空：人数上限置空 */
PRINT N'[非空] 把教学班人数上限设为 NULL';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JN1', 'C01', 'T01', 'A101', 'T2', 6, 1, 16, 5, 6, NULL;
    PRINT N'实测：写入成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A6 取值范围：容量 0、星期 8、起始周 > 结束周、开始节 > 结束节 */
PRINT N'[取值范围] 四次非法取值';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JR1', 'C01', 'T01', 'A101', 'T2', 6, 1, 16, 5, 6, 0;
    PRINT N'实测-容量0：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-容量0：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddClass 'JR2', 'C01', 'T01', 'A101', 'T2', 8, 1, 16, 5, 6, 3;
    PRINT N'实测-星期8：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-星期8：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddClass 'JR3', 'C01', 'T01', 'A101', 'T2', 6, 10, 5, 5, 6, 3;
    PRINT N'实测-起始周>结束周：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-起始周>结束周：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddClass 'JR4', 'C01', 'T01', 'A101', 'T2', 6, 1, 16, 3, 2, 3;
    PRINT N'实测-开始节>结束节：成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-开始节>结束节：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A7 联合主码：同一学生同一教学班，仅改选课时间再插一次 */
PRINT N'[联合主码] 已存在 S01–J01，仅改选课时间重复插入';
BEGIN TRY
    INSERT INTO dbo.Enrollment (student_no, tc_no, select_time)
    VALUES (N'S01', N'J01', '2026-12-29 12:00:00');
    PRINT N'实测：插入成功（未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* A8 合法数据：有效编号建班 + 符合条件的学生选课 */
PRINT N'[合法数据] 用有效编号建班 JT1，再为 S02 新增选课记录';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JT1', 'C03', 'T02', 'B203', 'T2', 6, 1, 16, 5, 6, 3;
    PRINT N'实测-建班：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-建班：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S02', 'JT1';
    PRINT N'实测-选课：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-选课：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* 清理临时数据 */
DELETE FROM dbo.Enrollment    WHERE tc_no = 'JT1';
DELETE FROM dbo.TeachingClass WHERE tc_no = 'JT1';
PRINT N'临时数据 JT1 已清理';
GO


PRINT N'';
PRINT N'========== 三、管理员开班检查 01–03 ==========';

/* 01 教室冲突：李老师 A101 周二 2–3 节，先第 8 周，后第 9 周 */
PRINT N'[01 教室冲突] 李老师 T02 在 A101 开 J02（周二第 2–3 节），先排第 8 周';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J02', 'C01', 'T02', 'A101', 'T2', 2, 8, 8, 2, 3, 4;
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[01 教室冲突] 同一班改排第 9 周';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J02', 'C01', 'T02', 'A101', 'T2', 2, 9, 9, 2, 3, 4;
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* 02 教师冲突：王老师 A102 第 4 周周二，先第 2 节，再第 3 节 */
PRINT N'[02 教师冲突] 王老师 T01 在 A102 开 J03（第 4 周周二），先排第 2 节';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J03', 'C03', 'T01', 'A102', 'T2', 2, 4, 4, 2, 2, 3;
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[02 教师冲突] 改为第 3 节';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J03', 'C03', 'T01', 'A102', 'T2', 2, 4, 4, 3, 3, 3;
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* 03 教室容量：J04 在 A102（5 座），先 6 人，再 5 人 */
PRINT N'[03 教室容量] 按上表开 J04（A102，5 座），先设人数上限 6';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J04', 'C02', 'T02', 'A102', 'T2', 2, 4, 4, 2, 2, 6;
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[03 教室容量] 改为 5 人';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J04', 'C02', 'T02', 'A102', 'T2', 2, 4, 4, 2, 2, 5;
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO


PRINT N'';
PRINT N'========== 五、学生选课与管理员调课 04–06 ==========';

/* 准备：按上页参数开设 J05 */
PRINT N'[准备] 开设 J05（C02、陈老师、B203、周二 3–4 节、3 人）';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J05', 'C02', 'T03', 'B203', 'T2', 2, 1, 16, 3, 4, 3;
    PRINT N'实测：成功';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

PRINT N'[04 学生冲突] S01 选 J04（第 4 周周二第 2 节，与 J01 重叠）';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J04';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[04 学生冲突] S01 选 J05（周二 3–4 节，与 J01 相邻）';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J05';
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT N'S01 在 J01 的有效选课条数' AS 检查项,
       (SELECT COUNT(*) FROM dbo.Enrollment WHERE student_no = 'S01'
          AND tc_no = 'J01' AND drop_time IS NULL) AS 条数;
GO

PRINT N'[05 同班重复] S01 再次选择 J01';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J01';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT N'S01 在 J01 的有效选课条数' AS 检查项,
       (SELECT COUNT(*) FROM dbo.Enrollment WHERE student_no = 'S01'
          AND tc_no = 'J01' AND drop_time IS NULL) AS 条数;
GO

PRINT N'[06 同课跨班] S01 再选 J02（同为 T2 的 C01）';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J02';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT e.tc_no, tc.course_no, tc.semester
  FROM dbo.Enrollment e JOIN dbo.TeachingClass tc ON tc.tc_no = e.tc_no
 WHERE e.student_no = 'S01' AND tc.course_no = 'C01' AND e.drop_time IS NULL;
GO


PRINT N'';
PRINT N'========== 六、容量、退课与跨学期 07–09 ==========';

PRINT N'[准备] 开设 J06（C04、陈老师、B203、周五 1–2 节、2 人）';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J06', 'C04', 'T03', 'B203', 'T2', 5, 1, 16, 1, 2, 2;
    PRINT N'实测：成功';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

PRINT N'[07 满班] S01 选 J06';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J06';
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'J06';

PRINT N'[07 满班] S02 选 J06';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S02', 'J06';
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'J06';

PRINT N'[07 满班] S03 选 J06（应被拒绝）';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S03', 'J06';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'J06';
SELECT student_no, s_name, 状态 FROM dbo.v_ClassRoster WHERE tc_no = 'J06' ORDER BY student_no;
GO

PRINT N'[08 退课] S02 退出 J06';
BEGIN TRY
    EXEC dbo.usp_DropCourse 'S02', 'J06';
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'J06';

PRINT N'[08 补选] S03 再选 J06';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S03', 'J06';
    PRINT N'实测：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'J06';
SELECT student_no, s_name, 状态 FROM dbo.v_ClassRoster WHERE tc_no = 'J06' ORDER BY student_no;
GO

PRINT N'[09 跨学期] T3 学期开设 J07（沿用 J01 的课程、教师、教室、周次、节次）';
BEGIN TRY
    EXEC dbo.usp_AddClass 'J07', 'C01', 'T01', 'A101', 'T3', 2, 1, 8, 1, 2, 4;
    PRINT N'实测-开班：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测-开班：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[09 跨学期] S01 选入 J07';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S01', 'J07';
    PRINT N'实测-选课：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测-选课：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, course_no, semester, max_student, enrolled FROM dbo.v_ClassQuota
 WHERE tc_no IN ('J01', 'J07') ORDER BY tc_no;
GO


PRINT N'';
PRINT N'========== 七、先修课合格检查 10–11 ==========';

PRINT N'[准备] 开设课程A 的 T2 教学班 JA';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JA', 'A', 'T03', 'B203', 'T2', 2, 1, 16, 5, 6, 3;
    PRINT N'实测：成功';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

PRINT N'[10 缺少成绩] S04 未修 D 直接申请 JA';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S04', 'JA';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[10 缺少成绩] 补入 S04 在 T1 的 D 选课记录（成绩暂不录入）';
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S04', 'P03', NULL;
    PRINT N'实测-补记录：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补记录：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[10 缺少成绩] 成绩为空时再申请 JA';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S04', 'JA';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'JA';
GO

PRINT N'[11 及格边界] 把 S04 的 D 成绩设为 59';
BEGIN TRY
    EXEC dbo.usp_SetScore 'S04', 'P03', 59;
    PRINT N'实测-录成绩：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-录成绩：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S04', 'JA';
    PRINT N'实测-申请：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-申请：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[11 及格边界] 把 S04 的 D 成绩改为 60';
BEGIN TRY
    EXEC dbo.usp_SetScore 'S04', 'P03', 60;
    PRINT N'实测-录成绩：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-录成绩：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S04', 'JA';
    PRINT N'实测-申请：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测-申请：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no = 'JA';
SELECT student_no, s_name, 状态, score FROM dbo.v_ClassRoster WHERE tc_no = 'JA' ORDER BY student_no;
GO

PRINT N'';
PRINT N'========== 期末状态核对 ==========';
SELECT tc_no, course_no, semester, week_day, start_section, end_section,
       start_week, end_week, max_student, enrolled, remaining
  FROM dbo.v_ClassQuota ORDER BY semester, tc_no;
SELECT student_no, tc_no, score, drop_time FROM dbo.Enrollment ORDER BY student_no, tc_no;
GO
