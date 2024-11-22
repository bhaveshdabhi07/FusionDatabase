SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Booking_Staff_Medical_Validity_Report]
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
--Created By		:  Bhavesh Dabhi 
--Created Date		:  21/11/2024
--Modified by		:    
--Modified Date		:    
--Comments			:  
--------------------------------------------  

Declare @SancPermitTypeID int = (select TOP 1 LookupID from Lookup where Class = 'StaffPermitType' AND Value = 'Sanc')
Declare @IndemnityPermitTypeID int = (select TOP 1 LookupID from Lookup where Class = 'StaffPermitType' AND Value = 'Indemnity')

Select  
  S.StaffNum,
  S.Firstname,
  S.Surname,  
  jr.JobRoles as [JobRole],
  S.IDNum,  
  MAX(sp.PermitValue) as SancNo,
  MAX(sp.ExpiryDate) as SancExpiryDate,
  MAX(intp.PermitValue) as IndemnityNo,
  MAX(intp.ExpiryDate) as IndemnityExpiryDate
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
 LEFT JOIN StaffPermit spt on S.StaffID = spt.StaffID
 LEFT JOIN (select * from Permit where PermitTypeID = @SancPermitTypeID) sp on spt.PermitID = sp.ID
 LEFT JOIN (select * from Permit where PermitTypeID = @IndemnityPermitTypeID) intp on spt.PermitID = intp.ID
LEFT JOIN StaffCalendarAssignee SCAA on SCAA.StaffCalendarID = SC.StaffCalendarID
LEFT OUTER JOIN 
(
SELECT  StaffID
       ,STUFF((SELECT ', ' + CAST(DIV.Value AS VARCHAR(10)) [text()]
         FROM StaffJobRoleMapping sbj
			Left Join Lookup DIV 
			ON sbj.JobRoleID = DIV.LookupID
			where sbj.StaffID = t.StaffID
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') JobRoles
FROM StaffJobRoleMapping t
GROUP BY StaffID) jr ON jr.StaffID = S.StaffID 

 Where ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(T.TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(T.TimesheetDate as date) <= CAST(@EndDate as date)))  
 AND S.StaffNum IS NOT NULL  
 AND (@ClientName IS NULL OR E.Company LIKE '%'+E.Company+'%')  
 AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)  
 AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.Departmentid) +',' ,  ',' + @DivisionID + ',') > 0)  
 AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
 AND (@Assignee IS NULL OR CharIndex(',' + CAST(SCAA.StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0)
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
group by 
S.StaffNum,
S.Firstname,
S.Surname,  
jr.JobRoles,
S.IDNum
GO