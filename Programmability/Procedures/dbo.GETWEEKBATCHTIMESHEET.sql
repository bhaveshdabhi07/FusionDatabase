SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GETWEEKBATCHTIMESHEET](
@BatchID int,
@StartDate datetime,
@EndDate datetime,
@PrevWeekStartDate datetime,
@IsAdmin bit,
@IsRequiredBillable bit
) AS

--Created by : Mubin Saiyed
--Created date : 2019/07/05 14:16
--Last modified by : Bhavesh Dabhi
--Last modified : 2021/01/21 09:25
--Comments		:	resolved the issue of 


BEGIN
DECLARE @monthtotal decimal
DECLARE @yeartotal decimal
DECLARE @islastpost bit
DECLARE @lastcount int
DECLARE @lastdate datetime
DECLARE @nextcount1 int
DECLARE @nextcount2 int
DECLARE @isnextpost bit
DECLARE @skipcount1 int
DECLARE @skipcount2 int
DECLARE @isskipweek bit
DECLARE @PreviousCount int

/* Getting Timesheet weekly*/
SELECT T.TimesheetID,T.DeveloperID as UserID,u.FirstName + ' ' + u.Surname as UserName,T.EntityID,T.DevApptID,T.NeedInvoice,T.TimesheetDate,T.DeveloperID,T.ProjectID,T.ModuleID,T.ProjectStatus,T.HoursDone,T.CapturedDate,T.UniqueGroupID,
P.ProjectName,M.ModuleName,P.ProjectNum,M.DisableBillingStatus,
Cast(IIF(@IsRequiredBillable = 1,1,ISNULL(P.isBillable,0)) as bit) isBillable,P.BillingStatusID,LDS.[Status],M.TMcomRequired,M.TMrefRequired,
(Case
when  IsNull(M.UseDates,0) = 1
then M.StartDate
Else NULL end) as ModStartDate,
(Case
when  IsNull(M.UseDates,0) = 1
then M.EndDate
Else NULL end) as ModEndDate
FROM Timesheet T
JOIN BatchTimesheet bt on T.UniqueGroupID = bt.UniqueGroupID
join TimesheetBatch tb on bt.BatchID = tb.BatchID
left join Users u on T.DeveloperID = u.UserID
LEFT JOIN (SELECT DevapptID, DevApptStatus  FROM DevAppointment ) DA
ON T.DevApptID = DA.DevApptID
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum,isBillable,BillingStatusID FROM Projects) P
ON T.ProjectID = P.ProjectID
LEFT JOIN (SELECT distinct
ModuleID, ModuleName,MAStaffID,
(Case
when  IsNull(UseDates,0) = 1 --and @IsAdmin = 0
then
(Case
when MAStartDate is null and StartDate is null then null
when MAStartDate is null  then StartDate
when StartDate is null then MAStartDate
Else
(Case
when  StartDate > MAStartDate then StartDate Else MAStartDate end)
end)
Else NULL end) as StartDate,
(Case
when  IsNull(UseDates,0) = 1 --and @IsAdmin = 0
then
(Case
when MAEndDate is null and EndDate is null then null
when MAEndDate is null then EndDate
when EndDate is null then MAEndDate
Else
(Case
when  EndDate < MAEndDate then EndDate Else MAEndDate end)
end)
Else NULL end) as EndDate,
UseDates,TMcomRequired,TMrefRequired,
CAST(ISNULL(DisableBillingStatus,0) as bit) as DisableBillingStatus
FROM V_MOD_MODAS) M
ON T.ModuleID= M.ModuleID AND u.StaffID = M.MAStaffID
LEFT JOIN (SELECT LookupID, Value as [Status] FROM Lookup) LDS
ON DA.DevApptStatus = LDS.LookupID
WHERE T.TimesheetDate>=@StartDate and T.TimesheetDate <@EndDate and bt.BatchID=@BatchID


/* Getting Devappointment weekly*/
SELECT DA.DevApptID,DA.CreateUserID,DA.ForUserID,DA.EntityID,DA.Date,DA.EndDate,DA.projectID,Da.ModuleID,DA.Notes,DA.DevApptStatus,LDS.[Status],DA.UniqueGroupID,
DA.Completed,DA.GeneralDescription, T.NeedInvoice, CAL.ClientActivityListID, DA.ClientActivityListItemID
FROM DevAppointment DA
LEFT JOIN (SELECT DevapptID, NeedInvoice,UniqueGroupID FROM Timesheet ) T
ON DA.DevApptID = T.DevApptID
left JOIN BatchTimesheet bt on T.UniqueGroupID = bt.UniqueGroupID
left join TimesheetBatch tb on bt.BatchID = tb.BatchID
left join Users u on DA.ForUserId = u.UserID
LEFT JOIN (SELECT ClientActivityListItemID, ClientActivityListID  FROM ClientActivityListItem ) CAL
ON DA.ClientActivityListItemID = CAL.ClientActivityListItemID
LEFT JOIN (SELECT LookupID, Value as [Status] FROM Lookup) LDS
ON DA.DevApptStatus = LDS.LookupID
WHERE Date>=@StartDate and Date <@EndDate and bt.BatchID=@BatchID


END
GO