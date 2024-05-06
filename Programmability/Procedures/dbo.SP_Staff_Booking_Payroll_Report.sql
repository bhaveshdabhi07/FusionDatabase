SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Payroll_Report]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ClientName varchar(500) = null,
@BookingIDs nvarchar(max) = null,
@Assignee nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS

DECLARE @PostedStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'POSTED_STATUS_FOR_TIMESHEET_CREATE')
DECLARE @PayrollStaffStatus int = (select Convert(int,SettingValue) from SystemSetting where SettingName = 'PAYROLL_STAFF_SHIFT_BOOKING_STATUS')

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

Declare @StaffCalendarIDs Table    
(    
  StaffCalendarID int    
)  

IF(@Assignee IS NOT NULL)
BEGIN
	insert into @StaffCalendarIDs
	select StaffCalendarID from StaffCalendarAssignee
	where CharIndex(',' + CAST(StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0
END

Select 
	SC.StaffCalendarID as [BookingID],
		[Division] = JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(DIV.Value,'') From SubLinkLookup JRD
Left Join Lookup DIV 
ON JRD.Value = DIV.LookupID
where JRD.Class = 'StaffJobRoleDivisions' AND JRD.LinkedTo = SC.JobRoleID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._'),
	E.Company as [Client],
	 [Department] = JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(l.Value,'') From BookingDepartmentMapping BDM Left Join Lookup l ON BDM.DepartmentID = l.LookupID Where BDM.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._'),
	ISNULL(ST.Value,'None') as [JobRole],
	SC.StartDate,
	SC.EndDate,
	ISNULL(SS.Value,'None') as Status,
	Convert(decimal(18,2),ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	(select COUNT(*) from StaffBookingMapping where StaffCalendarID = SC.StaffCalendarID) as TotalStaff,
	SB.Date,
	SB.StartTime,
	SB.EndTime,
	ISNULL(S.StaffNum,'') as StaffNum,
	S.Firstname + ' ' + S.Surname as StaffName,
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	EB.FirstName + ' ' + EB.Surname as ExportedBy,
	SB.DateExported,
	Convert(decimal(18,2),ISNULL(SB.TotalHours,SB.Hours)) as Hours,
	SB.StatusID,
	  JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(U.FirstName + ' ' + U.Surname,'') From StaffCalendarAssignee SCA Left Join Users U ON SCA.StaffID = U.UserID Where SCA.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._') as Assignee
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users SU
ON S.StaffID = SU.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join Lookup ST
ON SC.JobRoleID = ST.LookupID
Left Join Lookup SS
ON SC.StaffCalendarStatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left Join Users EB
ON SB.ExportedBy = EB.UserID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID 
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND (@BookingIDs IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarID) +',' ,  ',' + @BookingIDs + ',') > 0)
AND (@Assignee IS NULL OR SC.StaffCalendarID IN (select StaffCalendarID from @StaffCalendarIDs))
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
AND (SB.StatusID = @PostedStatus OR SB.StatusID = @PayrollStaffStatus)
GO