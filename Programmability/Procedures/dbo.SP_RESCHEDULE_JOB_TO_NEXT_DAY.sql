SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_RESCHEDULE_JOB_TO_NEXT_DAY]
AS

DECLARE @MoveJobToNextDay varchar(50) = (select SettingValue from SystemSetting where SettingName = 'MOVE_JOB_TO_NEXT_DAY')
DECLARE @StatusesForReschedJobs varchar(max) = (select SettingValue from SystemSetting where SettingName = 'RESCHEDULE_JOB_DATE_IF_STATUS_SET_TO')

IF OBJECT_ID(N'tempdb..#JobList', 'U') IS NOT NULL BEGIN DROP TABLE #JobList END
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

	Insert into #JobList(JobID,StartDate,EndDate)
	select ProjectID,DateStart,DateEnd
	from Projects p 
	where p.isjob = 1
	AND CAST(p.DateStart as date) < CAST(GETDATE() as date)
	AND CharIndex(',' + convert(varchar,p.ProjectStateID ) +',' ,  ',' + @StatusesForReschedJobs + ',') > 0

	DECLARE @JobID int
	DECLARE @DateStart datetime
	DECLARE @DateEnd datetime

	DECLARE db_cursor CURSOR FOR 
	SELECT JobID,StartDate,EndDate 
	FROM #JobList 
	
	OPEN db_cursor  
	FETCH NEXT FROM db_cursor INTO @JobID,@DateStart,@DateEnd  
	
	WHILE @@FETCH_STATUS = 0  
	BEGIN  
	      DECLARE @StartTime time = CAST(@DateStart as time)
		  DECLARE @EndTime time = CAST(@DateEnd as time)

		  DECLARE @SDate datetime = DATEADD(MINUTE, DATEPART(MINUTE, @StartTime), DATEADD(HH, DATEPART(HOUR, @StartTime), @Date))
		  DECLARE @EDate datetime = DATEADD(MINUTE, DATEPART(MINUTE, @EndTime), DATEADD(HH, DATEPART(HOUR, @EndTime), @Date))

		  insert into JobDetailLog(JobID,Type,OldValue,NewValue,Date,UserID)
		  values(@JobID,'JobDateChanged',FORMAT(@DateStart,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(@DateEnd,'dd/MM/yyyy hh:mm'),FORMAT(@SDate,'dd/MM/yyyy hh:mm') + ' - ' + FORMAT(@EDate,'dd/MM/yyyy hh:mm'),GETDATE(),1)

		  update Projects
		  set DateStart = @SDate,
		  DateEnd = @EDate
		  where ProjectID = @JobID
	
	      FETCH NEXT FROM db_cursor INTO @JobID,@DateStart,@DateEnd 
	END 
	
	CLOSE db_cursor  
	DEALLOCATE db_cursor
END
GO