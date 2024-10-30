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
--Created By :  Bhavesh Dabhi  
--Created Date :  30/05/2024  
--Modified by :  Freddy
--Modified Date :  2024/10/30
--Comments :  Changed logic to only display earliest Booking date
--------------------------------------------  


--DECLARe @StartDate datetime = '2024-10-01 00:00:00'
--DECLARe @EndDate datetime = '2024-10-05 00:00:00'
--DECLARe @DivisionID nvarchar(max) = null
--DECLARe @Status nvarchar(max) = null

Select
SB.StaffID,
ISNULL(S.StaffNum,'') as StaffNum,
ISNULL(S.Firstname,'') + ISNULL(' ' + S.Surname,'') as StaffName,
SC.StaffCalendarID,
ISNULL(U.FirstName,'') + ISNULL(' ' + U.Surname,'') as CreatedBy,
SB.[Date]
From (Select StaffID, MIN([Date]) as [Date], MIN(StaffCalendarID) as [StaffCalendarID] From StaffBookingDate Group By StaffID) SB
Left Join StaffCalendar SC
ON SB.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN Staff S
ON SB.StaffID = S.StaffID
Left Join Users U
ON SC.CreatedBy = U.UserID
Left Join LookupDivision JRD
on JRD.LookupID = SC.JobRoleID
where SC.StaffCalendarID IS NOT NULL
AND (@DivisionID is null OR CharIndex(',' + convert(varchar,JRD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@Status IS NULL OR CharIndex(',' + convert(varchar,SC.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
AND SB.Date BETWEEN @StartDate AND @EndDate
GO