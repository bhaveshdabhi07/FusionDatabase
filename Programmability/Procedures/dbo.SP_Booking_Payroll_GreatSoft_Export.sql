SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Booking_Payroll_GreatSoft_Export]
(
	@StartDate datetime = null,
	@EndDate datetime = null,
	@DivisionID nvarchar(max) = null,
	@CreatedBy nvarchar(max) = null,
	@Status nvarchar(max) = null,
	@ClientName varchar(500) = null,
	@BookingIDs nvarchar(max) = null
)
AS

Declare @JobRoleIDs Table    
(    
  JobRoleID int    
)  

IF(@DivisionID IS NOT NULL)
BEGIN
	insert into @JobRoleIDs
	select JRD.LinkedTo from SubLinkLookup JRD
	where JRD.Class = 'StaffJobRoleDivisions' AND CharIndex(',' + JRD.Value +',' ,  ',' + @DivisionID + ',') > 0

END

--DECLARE @StartDate datetime = '2024-02-01'
--DECLARE @EndDate datetime = '2024-02-29'

DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')

SET @EndDate = DateAdd(day,1,@EndDate)
Set @EndDate = DateAdd(second,-1,@EndDate)

Select 
	A.StaffNum,
	A.EDCode,
	Convert(decimal(18,2),SUM(A.[Amount])) AS [Amount]
From (
	Select
		S.StaffNum,
		AP.ItemCode as EDCode,
		SUM(T.HoursDone) * RA.RateAmount as [Amount]
	From Timesheet T
	Left Join StaffCalendar SC
	ON T.DocID = SC.StaffCalendarID
	left join Entity E
	ON SC.EntityID = E.EntityID
	Left Join Lookup ST
	ON SC.ShiftTypeID = ST.LookupID
	Left Join Users U
	ON T.DeveloperID = U.UserID
	Left Join Staff S
	ON U.StaffID = S.StaffID
	Left Join Modules M
	ON T.ModuleID = M.ModuleID
	Left Join AccPayrollItem AP
	ON M.PayrollItemID = AP.PayrollItemID
	Left Join (Select * From RateCardAmount Where ISNULL(IsCostToCompany,0) = 1) RA
	ON M.ModuleID = RA.ModuleID
	AND T.ProjectID = RA.ProjectID
	AND U.StaffID = RA.ConsultantID
	AND CAST(T.TimesheetDate as date) >= CAST(RA.ValidFrom as date) AND CAST(T.TimesheetDate as date)  <= CAST(RA.ValidTo as date)
	Where TimesheetDate BETWEEN @StartDate AND @EndDate
	AND S.StaffNum IS NOT NULL
	AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')
	AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
	AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))
	AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
	AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
	Group By S.StaffNum,AP.ItemCode, RA.RateAmount) A
Group By A.StaffNum,	A.[EDCode]
GO