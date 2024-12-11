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
--------------------------------------------  
--Created By		:   
--Created Date		:  
--Modified by		:  Bhavesh Dabhi  
--Modified Date		:  11/12/2024  
--Comments			:  Resolved client search issue
--------------------------------------------  
Select 
	DIV.Value as [Division],
	SC.StaffCalendarID as [VacancyNo],
	SB.[Date] as [Date],
	E.Company as [Client],
	ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as [Candidate],
	ISNULL(ST.Value,'None') as [JobFunction],
	ISNULL(U.FirstName,'') + ' ' +  ISNULL(U.Surname,'') as [Consultant],
	ISNULL(SS.Value,'None') as [ShiftState],
	ISNULL(SHT.Value,'None') as [ShiftType],
	Convert(decimal(18,2),ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [Hours],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0)) as [Payrate],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0)) as [ChargeRate],
	Convert(decimal(18,2),ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalPay],
	Convert(decimal(18,2),ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) as [TotalCharge],
	Convert(decimal(18,2),(ISNULL(SB.ChargeRate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0))) - (ISNULL(SB.Payrate,0) * ISNULL(SB.[TotalHours],ISNULL(SB.[Hours],0)))) as [GM],
	 sca.Assignee,
	 BST.Value as ShiftCalendarStatus,
	 SB.TimesheetPONumber
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
Left Join Staff S
ON SB.StaffID = S.StaffID
Left Join Users SU
ON S.StaffID = SU.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join Lookup SS
ON SB.StatusID = SS.LookupID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join Lookup BST
ON SC.StaffCalendarStatusID = BST.LookupID
 left join StaffBookingJobRole sbj
 ON sbj.StaffCalendarID = SC.StaffCalendarID AND sbj.JobRoleID = ISNULL(SB.JobRoleID,sbj.JobRoleID)
Left Join Lookup ST
ON ISNULL(SB.JobRoleID,sbj.JobRoleID) = ST.LookupID
Left Join LookupDivision JRD
ON ISNULL(SB.JobRoleID,sbj.JobRoleID) = JRD.LookupID
Left Join Lookup DIV 
ON JRD.DivisionID = DIV.LookupID
Left Join Lookup SHT
ON SB.ShiftTypeID = SHT.LookupID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = SU.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID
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
Where SC.StaffCalendarID IS NOT NULL
AND (@ClientName IS NULL OR E.Company LIKE '%'+@ClientName+'%')
AND (@CreatedBy is null OR CharIndex(',' + convert(varchar,SC.CreatedBy) +',' ,  ',' + @CreatedBy + ',') > 0)
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,S.DepartmentID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND (@Assignee IS NULL OR CharIndex(',' + CAST(SCAA.StaffID as varchar) +',' ,  ',' + @Assignee + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
AND ((@TimesheetCreatedStartDate IS NULL AND @TimesheetCreatedEndDate IS NULL) OR (CAST(T.CapturedDate as date) >= CAST(@TimesheetCreatedStartDate as date) AND CAST(T.CapturedDate as date) <= CAST(@TimesheetCreatedEndDate as date)))
group by 
DIV.Value,
SC.StaffCalendarID,
SB.[Date],
E.Company,
S.FirstName, 
S.Surname,
ST.Value,
U.FirstName,
U.Surname,
SS.Value,
SHT.Value,
SB.[TotalHours],
SB.Payrate,
SB.ChargeRate,
SB.[Hours],
 sca.Assignee,
 BST.Value,
 SB.TimesheetPONumber
GO