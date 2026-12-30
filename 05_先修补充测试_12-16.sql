/* ============================================================
   选课系统 数据库设计实训（11 张表版）
   05 先修资格补充测试 12–16
   前置：已执行 01、02、03、04（04 已在 T2 建好课程A 的 JA 班）
   依赖两个"新学生"（S05、S06）与两个"批改点"（补录成绩、改成绩），
   结果同样以“实测：拒绝/成功 + 提示”打印，可直接填验收表。
   ============================================================ */
USE XK_SelectCourse;
GO
SET NOCOUNT ON;
GO

/* 兼容：若 04 未执行，先补建 JA（参数与 04 一致） */
IF NOT EXISTS (SELECT 1 FROM dbo.TeachingClass WHERE tc_no = 'JA')
BEGIN
    EXEC dbo.usp_AddClass 'JA', 'A', 'T03', 'B203', 'T2', 2, 1, 16, 5, 6, 3;
    PRINT N'[准备] 已补建 JA';
END
GO

/* ---------- 12 缺先修 B：S05 已修 C（T0，90）、D（T1，85），未修 B ---------- */
PRINT N'[准备] S05 修读 C（T0，90）、D（T1，85）';
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S05', 'P01', 90;
    PRINT N'实测-补 C：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 C：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S05', 'P03', 85;
    PRINT N'实测-补 D：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 D：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[12 缺先修 B] S05 申请 JA';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S05', 'JA';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* ---------- 13 缺先修 D：S06 已修 C（T0，88）、B（T1，76），未修 D ---------- */
PRINT N'[准备] S06 修读 C（T0，88）、B（T1，76）';
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S06', 'P01', 88;
    PRINT N'实测-补 C：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 C：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S06', 'P02', 76;
    PRINT N'实测-补 B：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 B：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[13 缺先修 D] S06 申请 JA';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S06', 'JA';
    PRINT N'实测：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* ---------- 14 先修 D 已修但不及格：S06 补 D（T1，55） ---------- */
PRINT N'[14 先修不及格] S06 补 D（T1，55）';
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S06', 'P03', 55;
    PRINT N'实测-补 D：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 D：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S06', 'JA';
    PRINT N'实测-申请：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-申请：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* ---------- 15 先修课在同学期修读：T2 的 D 班及格也不算 ---------- */
PRINT N'[15 先修学期] 开设 T2 的 D 班 JD（A102、周三 3–4 节）';
BEGIN TRY
    EXEC dbo.usp_AddClass 'JD', 'D', 'T02', 'A102', 'T2', 3, 1, 16, 3, 4, 5;
    PRINT N'实测-建班：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-建班：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[15 先修学期] S06 在 T2 修 D（65 分）后再申请 JA';
BEGIN TRY
    EXEC dbo.usp_AddHistoryEnroll 'S06', 'JD', 65;
    PRINT N'实测-补 D(T2)：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-补 D(T2)：拒绝 → ' + ERROR_MESSAGE();
END CATCH
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S06', 'JA';
    PRINT N'实测-申请：成功（应拒绝，未通过）';
END TRY
BEGIN CATCH
    PRINT N'实测-申请：拒绝 → ' + ERROR_MESSAGE();
END CATCH
GO

/* ---------- 16 先修全部合格且学期正确：把 S06 的 T1 D 成绩改为 60 ---------- */
PRINT N'[16 先修合格] 把 S06 的 T1 D 成绩改为 60';
BEGIN TRY
    EXEC dbo.usp_SetScore 'S06', 'P03', 60;
    PRINT N'实测-录成绩：成功';
END TRY
BEGIN CATCH
    PRINT N'实测-录成绩：拒绝 → ' + ERROR_MESSAGE();
END CATCH
PRINT N'[16 先修合格] S06 申请 JA';
BEGIN TRY
    EXEC dbo.usp_SelectCourse 'S06', 'JA';
    PRINT N'实测-申请：成功（符合预期）';
END TRY
BEGIN CATCH
    PRINT N'实测-申请：拒绝 → ' + ERROR_MESSAGE();
END CATCH
SELECT tc_no, max_student, enrolled, remaining FROM dbo.v_ClassQuota WHERE tc_no IN ('JA', 'JD');
SELECT student_no, tc_no, score, drop_time FROM dbo.Enrollment
 WHERE student_no IN ('S05', 'S06') ORDER BY student_no, tc_no;
GO
-- （注：内容由AI生成）
