SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_CONSOLIDATED_WEEKLY_TECHNICIAN_REPORT]
(@TechnicianIDs nvarchar(max))
AS 
DECLARE @NextWeekStartDate datetime
DECLARE @NextWeekEndDate datetime
DECLARE @LastWeekStartDate datetime
DECLARE @LastWeekEndDate datetime
DECLARE @CurrentWeekStartDate datetime
DECLARE @CurrentWeekEndDate datetime
DECLARE @DateType int

set @DateType = (select (CASE WHEN SettingValue = '' THEN 2 ELSE CONVERT(int,SettingValue) END) from SystemSetting where SettingName = 'JOB_CONSOLIDATED_REPORT_DATES')

SET DATEFIRST 1 
set @NextWeekStartDate = (SELECT DATEADD(DAY,  8-DATEPART(WEEKDAY, GETDATE()), GETDATE()))
set @NextWeekEndDate = (SELECT DATEADD(DAY,  14-DATEPART(WEEKDAY, GETDATE()), GETDATE()))
set @CurrentWeekStartDate = (SELECT DATEADD(DAY,  1-DATEPART(WEEKDAY, GETDATE()), GETDATE()))
set @CurrentWeekEndDate = (SELECT DATEADD(DAY,  7-DATEPART(WEEKDAY, GETDATE()), GETDATE()))
set @LastWeekStartDate = (SELECT DATEADD(DAY, -6-DATEPART(WEEKDAY, GETDATE()), GETDATE()))
set @LastWeekEndDate = (SELECT DATEADD(DAY,  0-DATEPART(WEEKDAY, GETDATE()), GETDATE()))

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

CREATE TABLE #TEMP 
(
    JobID INT,
    TechnicianID int,
    Technician VARCHAR(4000),
    TechnicianImage VARCHAR(4000),
	StartDate datetime,
	EndDate datetime,
	IsCompleted bit,
	Type int
)

Insert Into #TEMP
select 
p.ProjectID,
t.StaffID as TechnicianID,
stf.Firstname + ' ' + stf.Surname as Technician,
stf.StaffPicture as TechnicianImage,
(CASE WHEN @DateType = 1 THEN p.DateStart ELSE p.CustomerDueDate END) as StartDate,
(CASE WHEN @DateType = 1 THEN p.DateEnd ELSE p.CustomerDueDate END) as EndDate,
ISNULL(p.IsComplete,0) as IsCompleted,
@DateType as Type
from Projects p
left join JobTechnician t on p.ProjectID = t.ProjectID and t.IsTechnician='true'
left join Staff stf on t.StaffID = stf.StaffID
where P.isJob = 1 
AND t.JobTechnicianID IS NOT NULL
AND ((@DateType = 1 AND ((CAST(p.DateStart as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.DateStart as date) <= CAST(@NextWeekEndDate as date)) 
OR (CAST(p.DateEnd as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.DateEnd as date) <= CAST(@NextWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(p.CustomerDueDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.CustomerDueDate as date) <= CAST(@NextWeekEndDate as date))))


select 
tt.TechnicianID,
tt.Technician,
tt.TechnicianImage,
(select COUNT(*) from #TEMP t
where t.IsCompleted = 1 AND t.TechnicianID = tt.TechnicianID AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@LastWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date))))) as JobCompleted,

(select COUNT(*) from #TEMP t
where t.IsCompleted = 0 AND t.TechnicianID = tt.TechnicianID AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@LastWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date))))) as JobsPending,

(select COUNT(*) from #TEMP t
where t.IsCompleted = 0 AND t.TechnicianID = tt.TechnicianID AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@CurrentWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@CurrentWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@CurrentWeekEndDate as date))))) as PlannedJobsThisWeek,

(select COUNT(*) from #TEMP t
where t.IsCompleted = 0 AND t.TechnicianID = tt.TechnicianID AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@NextWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@NextWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@NextWeekEndDate as date))))) as PlannedJobsNextWeek
from #TEMP tt
group by tt.TechnicianID,tt.Technician,tt.TechnicianImage

DROP TABLE #TEMP
GO