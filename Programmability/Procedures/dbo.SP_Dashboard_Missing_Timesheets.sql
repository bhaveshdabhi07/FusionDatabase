SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Dashboard_Missing_Timesheets]
AS

DECLARE @Today datetime = GetDate()

DECLARE @LastMonday datetime = Convert(datetime,CAST(DateAdd(day,-7,DateAdd(day,(-1) * (DatePart(dw,@Today) - 2),@Today)) as date))
DECLARE @LastSunday datetime = DateAdd(day,7,@LastMonday)
SET @LastSunday = DateAdd(second,-1,@LastSunday)


Select
	L.Value as [Department],
	ISNULL(S.Firstname,'') + ISNULL(' ' + ISNULL(S.Surname,''),'') as [Staff Member],
	--ISNULL(T.[Total Hours],0) as [Total Hours],
	--ISNULL(LP.Cnt,5) * U.Min_Time_Capture,
	(-1) * ((ISNULL(LP.Cnt,5) * U.Min_Time_Capture) - ISNULL(T.[Total Hours],0)) as [Hours]
From Users U
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join (Select DeveloperID, SUM(HoursDone) as [Total Hours] From Timesheet Where TimesheetDate BETWEEN @LastMonday AND @LastSunday Group by DeveloperID) T
ON U.USerID = T.DeveloperID
Left Join Lookup L
ON S.JobDepartment = L.LookupID
Left Join (Select
				COUNT(A.Value) as [Cnt],
				LeavedefaultID
			From LeaveProfileDetails PR
			CROSS APPLY string_split(PR.WorkDays,',') A
			Group By LeavedefaultID) LP
ON S.LeaveProfileID = LP.LeavedefaultID
Where S.isActive = 1
ANd S.ispermanent = 1
AND (ISNULL(LP.Cnt,5) * U.Min_Time_Capture) - ISNULL(T.[Total Hours],0) > 0
Order By L.Value, ISNULL(S.Firstname,'') +ISNULL(' ' + ISNULL(S.Surname,''),'')
GO