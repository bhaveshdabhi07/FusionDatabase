SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_JOB_CONSOLIDATED_WEEKLY_REPORT]
(@UserID int,
@TechnicianIDs nvarchar(max))
AS 

DECLARE @UserLevelID int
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

set @UserLevelID = (select UserLevelID from Users where UserID = @UserID)

Declare @JobIDs Table
(
  JobID int
)

if(@TechnicianIDs is not null and @TechnicianIDs != '')
Begin
		Insert into @JobIDs
		select ProjectID from JobTechnician jt where jt.IsTechnician='true' and
		CharIndex(',' + convert(varchar,jt.StaffID ) +',' ,  ',' + @TechnicianIDs + ',') > 0
End

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

CREATE TABLE #TEMP 
(
    JobID INT,
    Company VARCHAR(4000),
    Contacts NVARCHAR(MAX),
    InvoiceEntity VARCHAR(4000),
    QuoteNo bigint,
    ClientPO VARCHAR(4000),
	Status VARCHAR(4000),
    StatusColor VARCHAR(4000),
    JobType VARCHAR(4000),
    JobTypeColor VARCHAR(4000),
	StartDate datetime,
	EndDate datetime,
	IsCompleted bit,
	Type int
)

Insert Into #TEMP
select 
p.ProjectID,
e.Company,
Contacts = JSON_VALUE(
		   REPLACE(
		   (Select _ = ISNULL(EC.FirstName,'') + ISNULL(' ' + EC.Surname,'') From ProjContacts PC Left Join EntityContact EC ON PC.EntityContactID = EC.EntityContactID Where PC.ProjectID = p.ProjectID FOR JSON PATH)
			,'"},{"_":"',', '),'$[0]._'),
ie.Company as InvoiceEntity,
p.CEDocID as QuoteNo,
p.ClientPO,
s.Value as Status,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID),
ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @UserLevelID AND StatusID = P.ProjectStateID),'#000000')) as StatusColor,
jt.Value as JobType,
ISNULL(jt.Colour,'#000000') as JobTypeColor,
(CASE WHEN @DateType = 1 THEN p.DateStart ELSE p.CustomerDueDate END) as StartDate,
(CASE WHEN @DateType = 1 THEN p.DateEnd ELSE p.CustomerDueDate END) as EndDate,
ISNULL(p.IsComplete,0) as IsCompleted,
@DateType as Type
from Projects p
left join Entity e on p.EntityID = e.EntityID
left join Entity ie on p.InvoiceEntityID = ie.EntityID
left join Lookup s on p.ProjectStateID = s.LookupID
left join Lookup jt on p.ProjectTypeID = jt.LookupID
where P.isJob = 1 
AND (@TechnicianIDs IS NULL OR p.ProjectID IN (select DISTINCT JobID from @JobIDs))
AND ((@DateType = 1 AND ((CAST(p.DateStart as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.DateStart as date) <= CAST(@NextWeekEndDate as date)) 
OR (CAST(p.DateEnd as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.DateEnd as date) <= CAST(@NextWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(p.CustomerDueDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(p.CustomerDueDate as date) <= CAST(@NextWeekEndDate as date))))


select * from #TEMP t
where t.IsCompleted = 1 AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@LastWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date))))

select * from #TEMP t
where t.IsCompleted = 0 AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@LastWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@LastWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@LastWeekEndDate as date))))

select * from #TEMP t
where t.IsCompleted = 0 AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@CurrentWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@CurrentWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@CurrentWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@CurrentWeekEndDate as date))))

select * from #TEMP t
where t.IsCompleted = 1 AND
((@DateType = 1 AND ((CAST(t.StartDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@NextWeekEndDate as date)) 
OR (CAST(t.EndDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.EndDate as date) <= CAST(@NextWeekEndDate as date))))
OR (@DateType = 2 AND (CAST(t.StartDate as date) >= CAST(@NextWeekStartDate as date) AND 
CAST(t.StartDate as date) <= CAST(@NextWeekEndDate as date))))

DROP TABLE #TEMP
GO