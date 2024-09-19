SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RESCHEDULE_JOB_TO_NEXT_DAY]
AS

--Created By	:	Bhavesh
--Created Date	:	Not Sure
--Modified By	:	Freddy
--modified Date	:	2024/09/19
--Comments		:	Added function to move CustomerDueDate to the same as the Start Date if No Tech was scheduled

DECLARE @MoveJobToNextDay varchar(50) = (select SettingValue from SystemSetting where SettingName = 'MOVE_JOB_TO_NEXT_DAY')
DECLARE @StatusesForReschedJobs varchar(max) = (select SettingValue from SystemSetting where SettingName = 'RESCHEDULE_JOB_DATE_IF_STATUS_SET_TO')

IF OBJECT_ID(N'tempdb..#JobList', 'U') IS NOT NULL 
BEGIN 
	DROP TABLE #JobList 
END

CREATE TABLE #JobList
(
	ID int Identity(1,1),
	JobID int,
	StartDate datetime,
	EndDate datetime
)

IF(@MoveJobToNextDay = 'TRUE')
BEGIN

	DECLARE @Date datetime = CONVERT(date, GETDATE());

	INSERT INTO #JobList
	(
		JobID,StartDate,EndDate
	)
	SELECT 
		ProjectID,
		DateStart,
		DateEnd
	FROM Projects p 
	WHERE p.isjob = 1
	AND CAST(p.DateStart as date) < CAST(GETDATE() as date)
	AND CHARINDEX(',' + convert(varchar, p.ProjectStateID ) + ',' ,  ',' + @StatusesForReschedJobs + ',') > 0

	DECLARE @JobID int
	DECLARE @DateStart datetime
	DECLARE @DateEnd datetime

	DECLARE db_cursor CURSOR FOR 
	SELECT 
		JobID,
		StartDate,
		EndDate 
	FROM #JobList 
	
	OPEN db_cursor  
	FETCH NEXT FROM db_cursor INTO @JobID,@DateStart,@DateEnd  
	
	WHILE @@FETCH_STATUS = 0  
	BEGIN  
		DECLARE @StartTime time = CAST(@DateStart as time)
		DECLARE @EndTime time = CAST(@DateEnd as time)

		DECLARE @SDate datetime = DATEADD(MINUTE, DATEPART(MINUTE, @StartTime), DATEADD(HH, DATEPART(HOUR, @StartTime), @Date))
		DECLARE @EDate datetime = DATEADD(MINUTE, DATEPART(MINUTE, @EndTime), DATEADD(HH, DATEPART(HOUR, @EndTime), @Date))

		DECLARE @TechnicianCount int = 0
		SET @TechnicianCount = (Select Count(*) From JobTechnician Where ProjectID = @JobID)

		INSERT INTO JobDetailLog
		(
			JobID, [Type], OldValue, NewValue, [Date], UserID
		)
		VALUES
		(
			@JobID,
			'JobDateChanged',
			FORMAT(@DateStart,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(@DateEnd,'dd/MM/yyyy hh:mm'),
			FORMAT(@SDate,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(@EDate,'dd/MM/yyyy hh:mm'),GETDATE(),1)

		  UPDATE Projects
		  SET 
			DateStart = @SDate,
			DateEnd = @EDate
		  WHERE ProjectID = @JobID

		  IF (ISNULL(@TechnicianCount,0) = 0)
			BEGIN
				Update Projects
				Set CustomerDueDate = @SDate
				Where ProjectID = @JobID
			END


		  -- CallLog Insert
		INSERT [dbo].[CallLog]
		(
			[CallCreatorID], [CallDate], [EntityContactID], [DivID], [UserID], [CallDescription], [ApptDate], [AdvCall], 
			[CreateByID], [Date], [Enddate], [ReminderDate], [CallLogEntityID], ProjectID, isComplete, CallTypeID
		)
		SELECT 
			1,
			GETDATE(),
			P.EntityContactID,
			P.DivID,
			1,
			'Job Overdue',
			DATEADD(Day, -1, GETDATE()),
			1,
			1,
			P.DateStart,
			P.DateStart,
			P.DateStart,
			P.EntityID,
			@JobID,
			0,
			(SELECT TOP 1 LookupID FROM lookup WHERE class = 'calllog call type')
			FROM Projects P
			WHERE isJob = 1
			AND @JobID = P.ProjectID
	
	
	      FETCH NEXT FROM db_cursor INTO @JobID,@DateStart,@DateEnd 
	END 
	
	CLOSE db_cursor  
	DEALLOCATE db_cursor
END
GO