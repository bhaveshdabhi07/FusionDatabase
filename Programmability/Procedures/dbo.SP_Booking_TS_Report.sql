SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Booking_TS_Report]  
(  
 @StartDate datetime = null,  
 @EndDate datetime = null,  
 @DivisionID nvarchar(max) = null,  
 @CreatedBy nvarchar(max) = null,  
 @Status nvarchar(max) = null,  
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
  
Select  
  AP.ItemCode as PayrollCode,  
  T.TimesheetID,  
  T.TimesheetDate,  
  S.Firstname + ' ' + S.Surname as StaffName,  
  jr.Value as JobRole,  
  cb.FirstName + ' ' + cb.Surname as Consultant,  
  E.Company,  
  ISNULL(SBD.ChargeRate, 0 ) as ChargeRate,  
  ISNULL(Convert(decimal(18,2),RA.RateAmount), 0 ) as PayRate,  
  ISNULL(T.HoursDone,0) as Hours,  
  ST.Value as ShiftType,  
  ISNULL((SBD.ChargeRate * T.HoursDone),0) as TotalCharge,  
  ISNULL((Convert(decimal(18,2),RA.RateAmount) * T.HoursDone),0) as TotalPay,  
  ISNULL((SBD.ChargeRate * T.HoursDone) - (Convert(decimal(18,2),RA.RateAmount) * T.HoursDone),0) as Gross,
  JSON_VALUE(  
       REPLACE(  
        (Select _ = ISNULL(U.FirstName + ' ' + U.Surname,'') From StaffCalendarAssignee SCA Left Join Users U ON SCA.StaffID = U.UserID Where SCA.StaffCalendarID = SC.StaffCalendarID FOR JSON PATH)  
        ,'"},{"_":"',', '),'$[0]._') as Assignee
 From StaffBookingDate SBD  
 JOIN StaffCalendar SC  
 ON SBD.StaffCalendarID = SC.StaffCalendarID  
 JOIN Staff S  
 ON SBD.StaffID = S.StaffID  
 JOIN Users U  
 ON S.StaffID = U.StaffID  
 join Entity E  
 ON SC.EntityID = E.EntityID  
 join Projects P  
 ON E.EntityID = P.EntityID AND P.ProjectName = E.Company + CONVERT(varchar,SC.StartDate,112)  
 Join Lookup ST  
 ON SC.ShiftTypeID = ST.LookupID  
 join Lookup jr  
 ON SC.JobRoleID = jr.LookupID  
 Join Modules M  
 ON M.ProjectID = P.ProjectID AND M.ModuleName = jr.Value + ' - ' + ST.Value  
 JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.StartTime, 108)) AND T.DeveloperID = U.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = M.ModuleID AND T.ProjectID = P.ProjectID AND T.EntityID = E.EntityID  
 left join Users cb  
 ON sc.CreatedBy = cb.UserID  
 Left Join AccPayrollItem AP  
 ON M.PayrollItemID = AP.PayrollItemID  
 Left Join (Select * From RateCardAmount Where ISNULL(IsCostToCompany,0) = 1) RA  
 ON M.ModuleID = RA.ModuleID  
 AND T.ProjectID = RA.ProjectID  
 AND U.StaffID = RA.ConsultantID  
 AND CAST(T.TimesheetDate as date) >= CAST(RA.ValidFrom as date) AND CAST(T.TimesheetDate as date)  <= CAST(RA.ValidTo as date)  
 Where ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(T.TimesheetDate as date) <= CAST(@EndDate as date)))  
 AND S.StaffNum IS NOT NULL  
 AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')  
 AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)  
 AND (@DivisionID is null OR SC.JobRoleID IN (select JobRoleID from @JobRoleIDs))  
 AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
 AND (@Assignee IS NULL OR SC.StaffCalendarID IN (select StaffCalendarID from @StaffCalendarIDs))
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
GO