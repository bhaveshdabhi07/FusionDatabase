SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_RPT_Project_Summary_User_Hours] (@StartDate DateTime, @EndDate DateTime, @ProjectID int)
AS

--Created by		:	Hal Fynn
--Created date		:	2018/06/28 13:46
--Last modified by	:	Hal Fynn
--Last modified		:	2018/06/28 13:46


SET ANSI_WARNINGS OFF
SET NOCOUNT ON

/*
DECLARE @StartDate as DateTime
DECLARE @EndDate as DateTime
DECLARE @ProjectID as Int
SET @StartDate = '2017/01/31'
SET @EndDate = '2017/02/27'
SET @ProjectID = 2603
*/


--Ensure website-passed date is correct:
SET @EndDate = dateadd(day,1,convert(varchar,@EndDate,111))

SELECT 
UserID, 
S.[Staff],
SUM(CASE WHEN isnull([BillingstatusID],0) = 0 THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END) As [Billable Hours],
SUM(CASE WHEN isnull([BillingstatusID],0) <> 0 THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END) As [Non-Billable Hours],
SUM(CASE WHEN isnull([LineStatusID],0) = 5 THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END) As [Earned Value Hours],
SUM(DateDiff(n, DA.[Date], DA.EndDate) /60.00) as [Total Hours]
FROM	(	
		--Timesheets already authorised
		SELECT UserID as [ForuserID], ProjectID, ModuleID , null as [DevapptStatus], Timesheetdate as [Date], dateadd(n,TotalHours * 60.00 ,Timesheetdate) as [EndDate],EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0) as [BillingstatusID],isnull(LineStatusID,1) as [LineStatusId]
		FROM TimesheetBilling
		WHERE Timesheetdate Between @StartDate AND @EndDate
		AND ProjectID = @ProjectId
		) DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID,CosttoCompany, CASE WHEN isnull(Nickname,'') = '' THEN Firstname ELSE NickName END + ' ' + isnull(surname,'') as [Staff], StaffNum, JobDepartment, IsPermanent, DoNotShowOnBillingReport FROM Staff) S
ON U.StaffID = S.StaffID 
GROUP BY UserID, S.[Staff]
ORDER BY [Staff]

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO