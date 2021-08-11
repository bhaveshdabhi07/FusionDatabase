SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Status]
(
	@AtDate datetime
)
AS

---------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-06-30
--Modified By	:	
--Modified Date	:	
--Comments		:	
---------------------------------------------

----Test Params
--DECLARE @AtDate datetime = '2021-06-01'

SET @AtDate = DATEADD(day,1,@AtDate)

Select 
	S.StaffNum as [Staff No],
	ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') as [Staff Name],
		CASE WHEN S.ispermanent = 1 THEN 'Permanent' 
		WHEN S.IsContractor = 1 THEN 'Contractor'
		WHEN S.IsOther = 1 THEN 'Other' END as [Staff Type],
	ISNULL(D.Value,'') as [Division],
	ISNULL(B.Value,'') as [Business Unit],
	OPN.TimesheetDate as [Last Captured (Open)],
	REJ.TimesheetDate as [Last Rejected (Rejected)],
	PST.TimesheetDate as [Last Posted (Posted)],
	AUTH.TimesheetDate as [Last Authorised (Authorised)],
	CASE WHEN LEA.LeaveID IS NOT NULL THEN 'YES' ELSE 'NO' END as [Leave Approval Req],
	CASE WHEN LEA.LeaveID IS NOT NULL THEN 'Leave Approval Pending' 
		WHEN REJ.ForUserId IS NOT NULL THEN 'There is rejected time for this user'
		WHEN OPN.ForUserId IS NULL AND REJ.ForUserId IS NULL AND PST.ForUserId IS NULL AND AUTH.ForUserId IS NULL THEN 'Problem'
		WHEN S.doNotShowOnLastPostedTimesheetReport = 1 THEN 'No Timesheets Required'
		END as [Comment Logic]
From Staff S
Left Join Users U
ON S.StaffID = U.StaffID
Left Join Lookup D
ON S.Departmentid = D.LookupID
Left Join Lookup B
ON S.JobDepartment = B.LookupID
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Open' AND DA.[Date] < @AtDate Group By DA.ForUserId) OPN
ON U.UserID = OPN.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Posted' AND DA.[Date] < @AtDate Group By DA.ForUserId) PST
ON U.UserID = PST.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Authorised' AND DA.[Date] < @AtDate Group By DA.ForUserId) AUTH
ON U.UserID = AUTH.ForUserId
Left Join (Select MAX(DA.[Date]) as [TimesheetDate],DA.ForUserId From DevAppointment DA Left Join Lookup L ON DA.DevApptStatus = L.LookupID Where L.Value = 'Declined' AND DA.[Date] < @AtDate Group By DA.ForUserId) REJ
ON U.UserID = REJ.ForUserId
Left Join (Select * From Leave Where ISNULL(IsGranted,0) = 0 AND ISNULL(IsRejected,0) = 0 AND StartDate < @AtDate) LEA
ON S.StaffID = LEA.UserID
Where ISNULL(S.IsActive,0) = 1
GO