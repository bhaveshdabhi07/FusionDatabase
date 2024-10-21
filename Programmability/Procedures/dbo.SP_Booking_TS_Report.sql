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
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  11/07/2024  
--Comments			:  Added Reference No in the SP.
--------------------------------------------  

Select  
  AP.ItemCode as PayrollCode,  
  T.TimesheetID,  
  T.TimesheetDate, 
  S.StaffNum,
  S.Firstname + ' ' + S.Surname as StaffName,  
  div.Value as Division,
  jr.Value as JobRole,  
  cb.FirstName + ' ' + cb.Surname as Consultant,  
  E.Company,  
  ISNULL(SBD.ChargeRate, 0) as ChargeRate,  
  ISNULL(SBD.Payrate, 0) as PayRate,  
  ISNULL(T.HoursDone,0) as Hours,  
  ST.Value as ShiftType,  
  ISNULL((SBD.ChargeRate * T.HoursDone),0) as TotalCharge,  
  ISNULL((ISNULL(SBD.Payrate, 0) * T.HoursDone),0) as TotalPay,  
  ISNULL((SBD.ChargeRate * T.HoursDone) - (ISNULL(SBD.Payrate, 0) * T.HoursDone),0) as Gross,
  sca.Assignee,
  ISNULL(EB.FirstName,'') + ' ' + ISNULL(EB.Surname,'') as ExportedBy,
  SBD.DateExported,
  dm.DocNo as InvoiceNo,
  SBD.Reference
 From StaffBookingDate SBD  
 JOIN StaffCalendar SC  
 ON SBD.StaffCalendarID = SC.StaffCalendarID  
 JOIN Staff S  
 ON SBD.StaffID = S.StaffID  
 JOIN Users U  
 ON S.StaffID = U.StaffID  
 join Entity E  
 ON SC.EntityID = E.EntityID  
  JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SBD.Date, 112) + ' ' + CONVERT(CHAR(8), SBD.StartTime, 108)) AND T.DeveloperID = U.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SBD.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID  
 Join Lookup ST  
 ON SC.ShiftTypeID = ST.LookupID 
 Left Join Users EB
ON SBD.ExportedBy = EB.UserID
 Join Modules M  
 ON SBD.ModuleID = M.ModuleID
 left join Users cb  
 ON sc.CreatedBy = cb.UserID  
 Left Join AccPayrollItem AP  
 ON M.PayrollItemID = AP.PayrollItemID 
 left join StaffBookingJobRole sbj
 ON sbj.StaffCalendarID = SC.StaffCalendarID AND sbj.JobRoleID = ISNULL(SBD.JobRoleID,sbj.JobRoleID)
 left join Lookup jr  
 ON ISNULL(SBD.JobRoleID,sbj.JobRoleID) = jr.LookupID 
 Left Join LookupDivision JRD 
on JRD.LookupID = ISNULL(SBD.JobRoleID,sbj.JobRoleID)
left join lookup div on JRD.DivisionID = div.LookupID
left join DEBTOR_MASTER dm on SBD.InvoiceID = dm.DocID
LEFT JOIN StaffCalendarAssignee SCAA on SCAA.StaffCalendarID = SC.StaffCalendarID
LEFT OUTER JOIN
(
SELECT  StaffCalendarID
       ,STUFF((SELECT ', ' + CAST(ISNULL(UU.FirstName + ' ' + UU.Surname,'') AS VARCHAR(10)) [text()]
         FROM StaffCalendarAssignee SCAA
Left Join Users UU ON SCAA.StaffID = UU.UserID
         WHERE StaffCalendarID = t.StaffCalendarID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') Assignee
FROM StaffCalendarAssignee t
GROUP BY StaffCalendarID) sca ON sca.StaffCalendarID = SC.StaffCalendarID

 Where ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(T.TimesheetDate as date) <= CAST(@EndDate as date)))  
 AND S.StaffNum IS NOT NULL  
 AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')  
 AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)  
 AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)  
 AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
 AND (@Assignee IS NULL OR CharIndex(',' + CAST(SCAA.StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0)
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
group by 
 AP.ItemCode,  
  T.TimesheetID,  
  T.TimesheetDate,
  S.StaffNum,
  S.Firstname,
  S.Surname,  
  div.Value,
  jr.Value ,  
  cb.FirstName,
  cb.Surname,  
  E.Company,  
  SBD.ChargeRate,  
  SBD.Payrate,  
  T.HoursDone,  
  ST.Value,  
  SBD.ChargeRate,  
  sca.Assignee,
  SBD.ExportedBy,
  SBD.DateExported,
  EB.FirstName,
  EB.Surname,
  dm.DocNo,
  SBD.Reference
GO