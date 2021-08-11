SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Populate_Generic_Report_Tables]
AS
-----------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021/04/30

-----------------------------------------------

DECLARE @FirstDay datetime = DATEADD(m, DATEDIFF(m, 0, GETDATE()), 0)
DECLARE @CallCount int = (Select Count(*) From GenericReportDataTable Where ReportType = 'Calls MTD')
DECLARE @AppointmentCount int = (Select Count(*) From GenericReportDataTable Where ReportType = 'Appointments MTD')
DECLARE @UnlinkedAccount int = (Select COUNT(*) From GenericReportDataTable Where ReportType = 'Unlinked Accounts')
DECLARE @LinkedAccount int = (Select COUNT(*) From GenericReportDataTable Where ReportType = 'Linked Accounts')


IF @CallCount = 0
BEGIN
Insert into GenericReportDataTable (ID,ReportType,DateUpdated,[1],[2])
Select 
	MAX(CONVERT(varchar,A.CallLogID)) + '#' + CONVERT(varchar,A.UserID) as [ID], 
	'Calls MTD',
	GETDATE(),
	U.UserID,
	COUNT(*)
From CallLog A
Left Join Users U
ON A.userid = U.UserID
Where A.[Date] > @FirstDay
Group By A.UserID,U.UserID
END
ELSE
BEGIN
Update G
Set DateUpdated = GetDate(),
[2] = A.[Count]
From GenericReportDataTable G
Left Join (Select 	GETDATE() as [Date],	U.UserID,	COUNT(*) as [Count]	From CallLog A Left Join Users U ON A.userid = U.UserID Where A.[Date] > @FirstDay Group By A.UserID,U.UserID) A
ON G.[1] = A.UserID
Where G.ReportType = 'Calls MTD'
END


IF @AppointmentCount = 0
BEGIN
Insert into GenericReportDataTable (ID,ReportType,DateUpdated,[1],[2])
Select 
	MAX(CONVERT(varchar,A.AppointmentID)) + '#' + CONVERT(varchar,A.UserID) as [ID], 
	'Appointments MTD',
	GETDATE(),
	U.UserID,
	COUNT(*)
From Appointment A
Left Join Users U
ON A.userid = U.UserID
Where A.[Date] > @FirstDay
Group By A.UserID,U.UserID
END
ELSE
BEGIN
Update G
Set DateUpdated = GetDate(),
[2] = A.[Count]
From GenericReportDataTable G
Left Join (Select 	GETDATE() as [Date],	U.UserID,	COUNT(*) as [Count]	From Appointment A Left Join Users U ON A.userid = U.UserID Where A.[Date] > @FirstDay Group By A.UserID,U.UserID) A
ON G.[1] = A.UserID
Where G.ReportType = 'Appointments MTD'
END


IF @UnlinkedAccount = 0
BEGIN
Insert into GenericReportDataTable (ID,ReportType,DateUpdated,[1],[2])
Select 
	MAX(CONVERT(varchar,A.EntityID)) + '#' + CONVERT(varchar,U.UserID) as [ID], 
	'Unlinked Accounts',
	GETDATE(),
	U.UserID,
	COUNT(*)
From Entity A
Left Join Users U
ON A.SalesConsID = U.StaffID
Where A.InActive = 1 AND U.UserID Is NOT NULL
Group By U.UserID
END
ELSE
BEGIN
Update G
Set DateUpdated = GetDate(),
[2] = A.[Count]
From GenericReportDataTable G
Left Join (Select 	GETDATE() as [Date],	U.UserID,	COUNT(*) as [Count] From Entity A Left Join Users U ON A.SalesConsID = U.StaffID Where A.InActive = 1  AND U.UserID Is NOT NULL Group By U.UserID) A
ON G.[1] = A.UserID
Where G.ReportType = 'Unlinked Accounts'
END

IF @LinkedAccount = 0
BEGIN
Insert into GenericReportDataTable (ID,ReportType,DateUpdated,[1],[2])
Select 
	MAX(CONVERT(varchar,A.EntityID)) + '#' + CONVERT(varchar,U.UserID) as [ID], 
	'Linked Accounts',
	GETDATE(),
	U.UserID,
	COUNT(*)
From Entity A
Left Join Users U
ON A.SalesConsID = U.StaffID
Where ISNULL(A.InActive,0) = 0 AND U.UserID Is NOT NULL
Group By U.UserID
END
ELSE
BEGIN
Update G
Set DateUpdated = GetDate(),
[2] = A.[Count]
From GenericReportDataTable G
Left Join (Select 	GETDATE() as [Date],	U.UserID,	COUNT(*) as [Count] From Entity A Left Join Users U ON A.SalesConsID = U.StaffID Where ISNULL(A.InActive,0) = 0 AND U.UserID Is NOT NULL Group By U.UserID) A
ON G.[1] = A.UserID
Where G.ReportType = 'Linked Accounts'
END
GO