SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Staff_Booking_Report]
(
@StartDate datetime = null,
@EndDate datetime = null,
@DivisionID nvarchar(max) = null,
@CreatedBy nvarchar(max) = null,
@Status nvarchar(max) = null,
@ReportName varchar(500) = null,
@ClientName varchar(500) = null,
@Assignee nvarchar(max) = null,
@TimesheetCreatedStartDate datetime = null,
@TimesheetCreatedEndDate datetime = null
)
AS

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
	DIV.Value as [Division],
	SC.StaffCalendarID as [VacancyNo],
	SB.[Date] as [Date],
	E.Company as [Client],
	ISNULL(S.FirstName,'') + ISNULL(' ' + S.Surname,'') as [Candidate],
	ISNULL(ST.Value,'None') as [JobFunction],
	ISNULL(U.FirstName,'') + ISNULL(' ' + U.Surname,'') as [Consultant],
	ISNULL(SS.Value,'None') as [ShiftState],
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.[TotalHours],SB.[Hours])) as [Hours],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalCharge],
	Convert(decimal(18,2),(ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) - (ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0)))) as [GM],
	  JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(U.FirstName + ' ' + U.Surname,'') From StaffCalendarAssignee SCA Left Join Users U ON SCA.StaffID = U.UserID Where SCA.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._') as Assignee
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
Left Join Staff S
ON SB.StaffID = S.StaffID
Left Join Users SU
ON SU.StaffID = SU.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join Lookup ST
ON SC.JobRoleID = ST.LookupID
Left Join Lookup SS
ON SB.StatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup BST
ON SC.StaffCalendarStatusID = BST.LookupID
Left Join SubLinkLookup JRD
ON SC.JobRoleID = JRD.LinkedTo
AND JRD.Class = 'StaffJobRoleDivisions'
Left Join Lookup DIV 
ON JRD.Value = DIV.LookupID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID 
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND (@Assignee IS NULL OR SC.StaffCalendarID IN (select StaffCalendarID from @StaffCalendarIDs))
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
GO