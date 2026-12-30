/* ============================================================
   选课系统 数据库设计实训（11 张表版）
   03 业务脚本：开班 / 调课 / 选课 / 退课 / 录成绩 / 补登历史选课
   前置：已执行 01、02
   说明：业务规则统一由 01 的触发器把关，过程只做写入与必要的存在性判断，
        触发器抛出的错误号即“拒绝原因”。
   ============================================================ */
USE XK_SelectCourse;
GO
SET NOCOUNT ON;
GO

/* ---------- 1. 开班 ---------- */
CREATE PROCEDURE dbo.usp_AddClass
    @tc_no         varchar(20),
    @course_no     varchar(20),
    @teacher_no    varchar(20),
    @room_no       varchar(20),
    @semester      char(2),
    @week_day      tinyint,
    @start_week    tinyint,
    @end_week      tinyint,
    @start_section tinyint,
    @end_section   tinyint,
    @max_student   int
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.TeachingClass
        (tc_no, course_no, teacher_no, room_no, semester, week_day,
         start_week, end_week, start_section, end_section, max_student)
    VALUES
        (@tc_no, @course_no, @teacher_no, @room_no, @semester, @week_day,
         @start_week, @end_week, @start_section, @end_section, @max_student);
END;
GO

/* ---------- 2. 调课（只改时间/教室/教师/容量，改后由触发器复核） ---------- */
CREATE PROCEDURE dbo.usp_AdjustClass
    @tc_no         varchar(20),
    @room_no       varchar(20) = NULL,
    @teacher_no    varchar(20) = NULL,
    @semester      char(2)     = NULL,
    @week_day      tinyint     = NULL,
    @start_week    tinyint     = NULL,
    @end_week      tinyint     = NULL,
    @start_section tinyint     = NULL,
    @end_section   tinyint     = NULL,
    @max_student   int         = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.TeachingClass
       SET room_no       = ISNULL(@room_no, room_no),
           teacher_no    = ISNULL(@teacher_no, teacher_no),
           semester      = ISNULL(@semester, semester),
           week_day      = ISNULL(@week_day, week_day),
           start_week    = ISNULL(@start_week, start_week),
           end_week      = ISNULL(@end_week, end_week),
           start_section = ISNULL(@start_section, start_section),
           end_section   = ISNULL(@end_section, end_section),
           max_student   = ISNULL(@max_student, max_student)
     WHERE tc_no = @tc_no;

    IF @@ROWCOUNT = 0
    BEGIN
        ;THROW 50031, N'调课失败：教学班号不存在。', 1;
    END;
END;
GO

/* ---------- 3. 选课 ---------- */
CREATE PROCEDURE dbo.usp_SelectCourse
    @student_no varchar(20),
    @tc_no      varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Enrollment (student_no, tc_no, select_time) VALUES (@student_no, @tc_no, GETDATE());
    PRINT N'选课成功：' + @student_no + N' → ' + @tc_no;
END;
GO

/* ---------- 4. 退课（置 drop_time；已录成绩的不能退） ---------- */
CREATE PROCEDURE dbo.usp_DropCourse
    @student_no varchar(20),
    @tc_no      varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Enrollment
       SET drop_time = GETDATE()
     WHERE student_no = @student_no
       AND tc_no = @tc_no
       AND drop_time IS NULL
       AND score IS NULL;

    IF @@ROWCOUNT = 0
    BEGIN
        ;THROW 50032, N'退课失败：无有效选课记录，或该记录已退课、已录入成绩。', 1;
    END;
    PRINT N'退课成功：' + @student_no + N' ✕ ' + @tc_no;
END;
GO

/* ---------- 5. 录成绩 ---------- */
CREATE PROCEDURE dbo.usp_SetScore
    @student_no varchar(20),
    @tc_no      varchar(20),
    @score      int
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Enrollment
       SET score = @score
     WHERE student_no = @student_no
       AND tc_no = @tc_no
       AND drop_time IS NULL;

    IF @@ROWCOUNT = 0
    BEGIN
        ;THROW 50033, N'录成绩失败：无该生该教学班的有效选课记录。', 1;
    END;
END;
GO

/* ---------- 6. 补登历史学期选课（成绩可空） ---------- */
CREATE PROCEDURE dbo.usp_AddHistoryEnroll
    @student_no varchar(20),
    @tc_no      varchar(20),
    @score      int = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Enrollment (student_no, tc_no, select_time, score)
    VALUES (@student_no, @tc_no, GETDATE(), @score);
END;
GO

PRINT N'03 业务脚本完成：usp_AddClass / usp_AdjustClass / usp_SelectCourse / usp_DropCourse / usp_SetScore / usp_AddHistoryEnroll';
GO
-- （注：内容由AI生成）
