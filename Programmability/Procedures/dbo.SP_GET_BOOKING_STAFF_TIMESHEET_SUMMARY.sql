SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_BOOKING_STAFF_TIMESHEET_SUMMARY]
(
@Start int,
@Length int,
@SortColumn int,
@SortDir varchar(10),
@StaffCalendarID int,
@UserID int,
@RoleID int
)
AS
--Created by : BHAVESH DABHI
--Created date : 2024/05/06
--Modified by : Mubin Saiyed
--Last modified : 2024/02/20
--Comments    : Added Capture Date Field

if @Length = -1 Set @Length = 2147483647

IF OBJECT_ID(N'tempdb..#TimesheetSummary', 'U') IS NOT NULL BEGIN DROP TABLE #TimesheetSummary END
CREATE TABLE #TimesheetSummary
(
ID int Identity(1,1),
StaffID int,
StaffName varchar(5000),
StaffNum varchar(5000),
StaffPicture varchar(5000),
TimesheetID int,
TimesheetDate datetime,
CapturedDate datetime,
HoursDone decimal(18,2),
ProjectName varchar(100),
ModuleName varchar(100),
Company varchar(100),
AccountNum varchar(100),
Description varchar(max),
ReferenceNo varchar(100),
Status varchar(100),
StatusColor varchar(100),
ShiftStatus varchar(100),
ShiftStatusColor varchar(100),
Payrate decimal(18,2)
)

INSERT INTO #TimesheetSummary
Select
sf.StaffID,
sf.Firstname + ' ' + ISNULL(sf.Surname,'') as StaffName,
sf.StaffNum,
sf.StaffPicture,
tm.TimesheetID,
tm.TimesheetDate,
tm.CapturedDate,
tm.HoursDone,
isnull(prj.ProjectName,'') as ProjectName,
mod.ModuleName,
ent.Company,
ent.AccountNum,
dev.Notes as Description,
dev.GeneralDescription as ReferenceNo,
lkp.Value as Status,
ISNULL(svc.StatusColor,'#000000') as StatusColor,
sst.Value as ShiftStatus,
ISNULL(sst.Colour,'#000000') as ShiftStatusColor,
sbd.Payrate
from Timesheet tm
	join DevAppointment dev
		on tm.DevApptID = dev.DevApptID
	join Users usr
		on dev.ForUserId = usr.UserID
	join Staff sf
		on usr.StaffID = sf.StaffID
	join Projects prj
		on tm.ProjectID = prj.ProjectID
	join Entity ent
		on prj.EntityID = ent.EntityID
	join Modules mod
		on tm.ModuleID = mod.ModuleID
	join Lookup lkp
		on dev.DevApptStatus = lkp.LookupID
	join StaffCalendar SC 
		on tm.DocID = SC.StaffCalendarID
	join StaffBookingDate SBD 
		on SBD.StaffCalendarID = SC.StaffCalendarID 
			AND 
				tm.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.StartTime, 108))
			AND 
				sf.StaffID = SBD.StaffID 
			AND 
				tm.ModuleID = SBD.ModuleID 
			AND 
				tm.ProjectID = SC.ProjectID 
			AND 
				tm.EntityID = SC.EntityID
	left join Lookup sst 
		on SBD.StatusID = sst.LookupID
	left join (select * from StatusViewColumn where ClassType = 'DevApptStatus' and isListStatus = 1) svc
on svc.StatusID = dev.DevApptStatus and (svc.UserID = @UserID OR svc.RoleID = @RoleID)
			where lkp.Class='devapptstatus' and sf.isActive='true' and tm.HoursDone is not null
				AND 
					tm.DocID = @StaffCalendarID
				AND 
					(svc.StatusViewColumnID IS NULL OR svc.UserID = @UserID OR svc.RoleID = @RoleID)


select * from #TimesheetSummary q
order by
CASE WHEN @SortColumn = 0 AND @SortDir = 'asc'
	THEN StaffName END ASC,
CASE WHEN @SortColumn = 0 AND @SortDir = 'desc'
	THEN StaffName END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
	THEN StaffNum END ASC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
	THEN StaffNum END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
	THEN TimesheetID END ASC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
	THEN TimesheetID END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
	THEN TimesheetDate END ASC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
	THEN TimesheetDate END DESC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'asc'
	THEN CapturedDate END ASC,
CASE WHEN @SortColumn = 4 AND @SortDir = 'desc'
	THEN CapturedDate END DESC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'asc'
	THEN HoursDone END ASC,
CASE WHEN @SortColumn = 5 AND @SortDir = 'desc'
	THEN HoursDone END DESC,
CASE WHEN @SortColumn = 6 AND @SortDir = 'asc'
	THEN ProjectName END ASC,
CASE WHEN @SortColumn = 6 AND @SortDir = 'desc'
	THEN ProjectName END DESC,
CASE WHEN @SortColumn = 7 AND @SortDir = 'asc'
	THEN ModuleName END ASC,
CASE WHEN @SortColumn = 7 AND @SortDir = 'desc'
	THEN ModuleName END DESC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'asc'
	THEN Status END ASC,
CASE WHEN @SortColumn = 8 AND @SortDir = 'desc'
	THEN Status END DESC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'asc'
	THEN ShiftStatus END ASC,
CASE WHEN @SortColumn = 9 AND @SortDir = 'desc'
	THEN ShiftStatus END DESC,
CASE WHEN @SortColumn = 0 AND @SortDir is null
	THEN TimesheetDate END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #TimesheetSummary

select COUNT(DISTINCT StaffID) from #TimesheetSummary

select SUM(HoursDone) from #TimesheetSummary
GO