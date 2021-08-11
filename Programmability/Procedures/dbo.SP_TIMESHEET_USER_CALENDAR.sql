SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_TIMESHEET_USER_CALENDAR](
@FromDate AS datetime,
@ToDate AS datetime,
@UserID AS INT,
@RoleID AS INT
)
AS
--Created by : MUBIN SAIYED
--Created date : 2019/07/04
--Modified by : MUBIN SAIYED
--Last modified : 2019/07/11

Declare @StatusViewColumn Table
(
StatusID int,
color nvarchar(max)
)

insert into @StatusViewColumn
select StatusID,StatusColor from StatusViewColumn
where UserID=@UserID and ClassType='DevApptStatus' and isListStatus=1 and isHidden != 1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor from StatusViewColumn
where RoleID=@RoleID and ClassType='DevApptStatus' and isListStatus=1 and isHidden != 1
END


SELECT TimesheetID as id,CONVERT(varchar, TimesheetDate,20) as start,CONVERT(varchar, dateadd(MINUTE,(60* HoursDone), TimesheetDate),20) as [end],Description as title,isnull(sc.color,'#ccc') as color,
HoursDone,TimesheetDate,SUBSTRING(DATENAME(dw, 
  CAST(DATEPART(m, TimesheetDate) AS VARCHAR) 
  + '/' 
  + CAST(DATEPART(d, TimesheetDate) AS VARCHAR) 
  + '/' 
  + CAST(DATEPART(yy,TimesheetDate) AS VARCHAR)),1,3)
   as Day
from V_TIMESHEET_LIST t
left join @StatusViewColumn sc on t.DevApptStatus = sc.StatusID
where (@FromDate IS NULL OR TimesheetDate >= @FromDate)
and (@ToDate IS NULL OR TimesheetDate < @ToDate)
and ForUserId  = @UserID
GO