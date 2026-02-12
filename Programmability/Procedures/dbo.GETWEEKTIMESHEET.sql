SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GETWEEKTIMESHEET](  
@UserID int,  
@StaffID int,  
@StartDate datetime,  
@EndDate datetime,  
@PrevWeekStartDate datetime,  
@isPartialPost bit,  
@isCapLastPost bit,  
@isCheckDate bit,  
@isCheckModDate bit,  
@IsAdmin bit,  
@IsActiveCheck bit,  
@IsRequiredBillable bit  
) AS  
  
--Created by : Mubin Saiyed  
--Created date : 2019/07/05 14:16  
--Last modified by : Hashir  
--Last modified : 2025/03/19 
--Comments  : Fixed total hour count issue   
  
  
BEGIN  
DECLARE @monthtotal decimal(18, 2)    
DECLARE @yeartotal decimal(18, 2)    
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
DECLARE @CharacterLength int = 30
  
/* Getting Timesheet weekly*/  
SELECT T.TimesheetID,T.EntityID,T.DevApptID,T.NeedInvoice,T.TimesheetDate,T.DeveloperID,T.ProjectID,T.ModuleID,T.ProjectStatus,T.HoursDone,T.CapturedDate,T.GroupID,  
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
LEFT JOIN (SELECT DevapptID, DevApptStatus  FROM DevAppointment ) DA  
ON T.DevApptID = DA.DevApptID  
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum,isBillable,BillingStatusID FROM Projects) P  
ON T.ProjectID = P.ProjectID  
LEFT JOIN (SELECT distinct  
ModuleID, ModuleName,  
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
FROM V_MOD_MODAS where MAStaffID=@StaffID) M  
ON T.ModuleID= M.ModuleID  
LEFT JOIN (SELECT LookupID, Value as [Status] FROM Lookup) LDS  
ON DA.DevApptStatus = LDS.LookupID  
WHERE T.TimesheetDate>=@StartDate and T.TimesheetDate <@EndDate and T.DeveloperID=@UserID  
  
  
/* Getting Devappointment weekly*/  
SELECT DA.DevApptID,DA.CreateUserID,DA.ForUserID,DA.EntityID,DA.Date,DA.EndDate,DA.projectID,Da.ModuleID,DA.Notes,DA.DevApptStatus,LDS.[Status],T.GroupID,  
DA.Completed,DA.GeneralDescription, T.NeedInvoice, 
DA.ClientActivityListID,
CAL.GeneralDescription as ClientActivityListName, 
DA.ClientActivityListItemID,
CALI.Description as ClientActivityListItemName
FROM DevAppointment DA  
LEFT JOIN (SELECT DevapptID, NeedInvoice,GroupID FROM Timesheet ) T  
ON DA.DevApptID = T.DevApptID  
LEFT JOIN (SELECT LookupID, Value as [Status] FROM Lookup) LDS  
ON DA.DevApptStatus = LDS.LookupID  
LEFT JOIN (SELECT ClientActivityListID, LEFT(GeneralDescription, @CharacterLength) AS GeneralDescription FROM ClientActivityList) CAL  
ON DA.ClientActivityListID = CAL.ClientActivityListID  
LEFT JOIN (SELECT ClientActivityListItemID, LEFT(Description, @CharacterLength) AS Description FROM ClientActivityListItem) CALI  
ON DA.ClientActivityListItemID = CALI.ClientActivityListItemID
WHERE Date>=@StartDate and Date <@EndDate and ForUserID=@UserID  
  
/* Getting Timesheet Template */  
SELECT distinct TT.TimesheetTemplateID,TT.EntityID,TT.ProjectID,TT.ModuleID,TT.[Description],TT.UserID,TT.ReferenceNo,TT.ProjectName,TT.ModuleName,TT.ProjectNum,  
TT.NeedInvoice,
TT.ClientActivityListID,
LEFT(TT.TaskName, @CharacterLength) as TaskName,
TT.ClientActivityListItemID,
LEFT(TT.SubTaskName, @CharacterLength) as SubTaskName,
(Case  
when  IsNull(TT.ModUseDates,0) = 1 --and @IsAdmin = 0  
then  
(Case  
when TT.ModAssStartDate is null and TT.ModStartDate is null then null  
when TT.ModAssStartDate is null  then TT.ModStartDate  
when TT.ModStartDate is null then TT.ModAssStartDate  
Else  
(Case  
when   TT.ModStartDate > TT.ModAssStartDate then TT.ModStartDate Else TT.ModAssStartDate end)  
end)  
Else NULL end) as ModStartDate,  
(Case  
when  IsNull(TT.ModUseDates,0) = 1 --and @IsAdmin = 0  
then  
(Case  
when TT.ModAssEndDate is null and TT.ModEndDate is null then null  
when TT.ModAssEndDate is null then TT.ModEndDate  
when TT.ModEndDate is null then TT.ModAssEndDate  
Else  
(Case  
when  TT.ModEndDate < TT.ModAssEndDate then TT.ModEndDate Else TT.ModAssEndDate end)  
end)  
Else NULL end) as ModEndDate,  
TT.TMcomRequired as TMcomRequired,  
TT.TMrefRequired as TMrefRequired,  
Cast(IIF(@IsRequiredBillable = 1,1,ISNULL(TT.isBillable,0)) as bit) isBillable,  
TT.DisableBillingStatus  
FROM V_TIMESHEET_TEMPLATE_LIST TT  
WHERE TT.UserID = @UserID  
AND  
(  
--Check is  the projects are active or not  
(TT.ProjDateStart  is null)  
OR  
(TT.ProjDateStart  is not null and isnull(TT.ProjUseDates,0) = 1 and @isCheckDate = 1 AND (@StartDate >= TT.ProjDateStart OR (TT.ProjDateStart between @StartDate and @EndDate)))  
OR  
(isnull(TT.ProjUseDates,0) = 0 AND Isnull(TT.IsComplete,0) = 0)  
OR  
@isCheckDate = 0  
--OR  
--@IsActiveCheck = 0  
--OR  
--@IsAdmin = 1  
)  
AND  
(  
--Check is  the projects are active or not  
(TT.ProjDateEnd  is null)  
OR  
(TT.ProjDateEnd  is not null and isnull(TT.ProjUseDates,0) = 1 and @isCheckDate = 1 AND (@EndDate <= TT.ProjDateEnd OR (TT.ProjDateEnd between @StartDate and @EndDate)))  
OR  
(isnull(TT.ProjUseDates,0) = 0 AND Isnull(TT.IsComplete,0) = 0)  
OR  
@isCheckDate = 0  
--OR  
--@IsActiveCheck = 0  
--OR  
--@IsAdmin = 1  
)  
  
AND  
(  
--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)  
(TT.ModAssStartDate  is null AND TT.ModUserID=@StaffID )  
OR  
(TT.ModAssStartDate  is not null and @isCheckModDate = 1 AND TT.ModUserID=@StaffID AND (@StartDate >= TT.ModAssStartDate OR (TT.ModAssStartDate between @StartDate and @EndDate)))  
OR  
@isCheckModDate = 0  
--OR  
--@IsAdmin = 1  
)  
AND  
(  
--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)  
(TT.ModAssEndDate is null AND TT.ModUserID=@StaffID)  
OR  
(TT.ModAssEndDate  is not null and @isCheckModDate = 1 AND TT.ModUserID=@StaffID AND (@EndDate <= TT.ModAssEndDate OR (TT.ModAssEndDate between @StartDate and @EndDate)))  
OR  
@isCheckModDate = 0  
--OR  
--@IsAdmin = 1  
)  
AND  
(  
--Uses the module's start and end dates to filter  
( TT.ModStartDate  is null)  
OR  
(TT.ModStartDate  is not null and isnull(TT.ModUseDates,0) = 1 and @isCheckDate = 1 AND (@StartDate >= TT.ModStartDate OR (TT.ModStartDate between @StartDate and @EndDate)))  
OR  
(isnull(TT.ModUseDates,0) = 0 AND TT.ModUserID=@StaffID)  
OR  
@isCheckDate = 0  
--OR  
--@IsAdmin = 1  
)  
AND  
(  
--Uses the module's start and end dates to filter  
( TT.ModEndDate  is null)  
OR  
(TT.ModEndDate  is not null and isnull(TT.ModUseDates,0) = 1 and @isCheckDate = 1 AND ( @EndDate <= TT.ModEndDate OR (TT.ModEndDate between @StartDate and @EndDate)))  
OR  
(isnull(TT.ModUseDates,0) = 0 AND TT.ModUserID=@StaffID)  
OR  
@isCheckDate = 0  
--OR  
--@IsAdmin = 1  
)  
AND  
(  
(@IsActiveCheck = 1 AND (TT.IsInActive !=1 or TT.IsInActive is null) )  
OR  
(@IsActiveCheck = 0)  
)  
  
  
  
/* Timesheet Month Total */  
set @monthtotal=(select sum(HoursDone) from Timesheet where  DeveloperID = @UserID and month(TimesheetDate) = month(@StartDate) and year(TimesheetDate) = year(@StartDate) and  
(TimesheetDate < @StartDate or TimesheetDate > @EndDate))  
select ISNULL(@monthtotal,0) AS MonthTotal  
  
/* Timesheet Year Total */  
set @yeartotal=(select sum(HoursDone) from Timesheet where DeveloperID = @UserID and year(TimesheetDate) = year(@StartDate) and  
(TimesheetDate < @StartDate or TimesheetDate > @EndDate))  
select ISNULL(@yeartotal,0) AS YearTotal  
  
set @islastpost=0  
IF @isCapLastPost =1  
BEGIN  
/*Checking last week posted */  
set @lastcount= (select COUNT(DevapptId) from DevAppointment DA LEFT JOIN Lookup LDS ON DA.DevApptStatus = LDS.LookupID  where (LDS.Value = 'Open' or LDS.Value = 'Declined') and ForUserID = @UserID and Date < @StartDate)  
  
IF(ISNULL(@lastcount,0) > 0)  
  BEGIN  
  set @islastpost=1  
  END  
ELSE  
  BEGIN  
if(@isPartialPost = 1)  
BEGIN  
set @lastdate=( select top 1 DA.Date  
FROM DevAppointment  DA  
LEFT JOIN Lookup LDS ON DA.DevApptStatus = LDS.LookupID  
Where (LDS.Value <> 'Open' or LDS.Value <> 'Declined') and  
ForUserID = @UserID and DA.Date < @StartDate  
order by DA.Date desc)  
IF @lastdate IS NOT NULL  
BEGIN  
IF  DATENAME(dw, @lastdate) != 'Friday' and DATENAME(dw, @lastdate) != 'Saturday' and DATENAME(dw, @lastdate) != 'Sunday'  
BEGIN  
set @islastpost=1  
END  
END  
END  
ELSE  
BEGIN  
set @islastpost=0  
END  
  END  
END  
  
select @islastpost as IsLastPost  
  
/* Checking next weekpost */  
set @isnextpost=0  
set @nextcount1 = (select count(DevApptID) from DevAppointment where ForUserID = @UserID and Date >= @EndDate) /* NextWeekStartDate */  
set @nextcount2 = (select count(DevApptID) from DevAppointment where Completed = 1 and ForUserID = @UserID and  Date >= @EndDate)/* NextWeekStartDate */  
if(isnull(@nextcount1,0) > 0 and isnull(@nextcount2,0) > 0  )  
BEGIN  
set @isnextpost=1  
END  
  
select @isnextpost as IsNextPosted  
  
/* checking skipped week */  
SET @isskipweek=0  
set @skipcount1 = (select count(DevApptID) from DevAppointment where ForUserID = @UserID and Date < @StartDate)  
   IF(ISNULL(@skipcount1,0) > 0)  
   BEGIN  
       set @skipcount2 = (select count(DevApptID) from DevAppointment where ForUserID = @UserID and Date >= @PrevWeekStartDate  and Date < @StartDate)  
   IF(ISNULL(@skipcount2,0) = 0)  
   BEGIN  
set @isskipweek = 1  
   END  
   END  
  
    select @isskipweek as IsSkipweek  
  
/* Get Timesheet week document File */  
select EntityDocumentID,Name DocumentFile from EntityDocument where IsTimesheet=1 and StartDate = @StartDate and staffid = @StaffID  
  
/* checking skipped week */  
SET @PreviousCount=0  
set @PreviousCount = (select count(DevApptID) from DevAppointment where ForUserID = @UserID and Date < @StartDate)  
  
select @PreviousCount as PreviousCount  
  
END
GO