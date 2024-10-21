SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_New_Staff_Report]
(
@StartDate datetime,
@EndDate datetime,
@DivisionID nvarchar(max) = null,
@Status nvarchar(max) = null
)
AS
--------------------------------------------  
--Created By		:  Bhavesh Dabhi  
--Created Date		:  30/05/2024  
--Modified by		:  Bhavesh Dabhi
--Modified Date		:  18/10/2024
--Comments			:  Changed join for job role
--------------------------------------------  

Select
	SB.StaffID,
	ISNULL(S.StaffNum,'') as StaffNum,
	ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'') as StaffName,
	SC.StaffCalendarID,
	ISNULL(U.FirstName,'') + ISNULL(' ' + U.Surname,'') as CreatedBy
From StaffBookingDate SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
LEFT JOIN Users devUser
ON SB.StaffID = devUser.StaffID
Left Join Entity E
ON SC.EntityID = E.EntityID
Left Join EntityContact EC
ON SC.EntityContactID = EC.EntityContactID
Left Join Users U
ON SC.CreatedBy = U.UserID
 Left Join StaffBookingJobRole sbj
on sbj.StaffCalendarID = SC.StaffCalendarID
Left Join LookupDivision JRD 
on JRD.LookupID = sbj.JobRoleID
Left JOIN Timesheet T  
 ON T.TimesheetDate = CONVERT(DATETIME, CONVERT(CHAR(8), SB.Date, 112) + ' ' + CONVERT(CHAR(8), SB.StartTime, 108)) AND T.DeveloperID = devUser.UserID   
 AND T.DocID = SC.StaffCalendarID AND T.ModuleID = SB.ModuleID AND T.ProjectID = SC.ProjectID AND T.EntityID = E.EntityID
where T.TimesheetID IS NULL
AND SC.StaffCalendarID IS NOT NULL
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND ((@StartDate IS NULL AND @EndDate IS NULL) OR (CAST(SB.Date as date) >= CAST(@StartDate as date) AND CAST(SB.Date as date) <= CAST(@EndDate as date)))
group by 
SB.StaffID,
S.StaffNum,
S.Firstname,
S.Surname,
SC.StaffCalendarID,
U.FirstName,
U.Surname
GO