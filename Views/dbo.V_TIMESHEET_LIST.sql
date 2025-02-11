SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_TIMESHEET_LIST] AS

Select 
tm.EntityID,
tm.DevApptID,
dev.ForUserId,
dev.CreateUserId,
tm.OutOfSpec,
tm.NeedInvoice,
billstat.LookupID as BillingStatusID,
billstat.Value as BillingStatusName,
tm.TimesheetDate
,tm.DeveloperID,
tm.ProjectID,
tm.ModuleID,
tm.ProjectStatus,
tm.HoursDone,
prj.ProjectTypeID as ProjectTypeID,
prj.ControllerID as ControllerID,
contr.FirstName+' '+contr.Surname as Controller,
lkptype.Value as ProjectType,
ProjmanStaff.FirstName + ' ' + ProjmanStaff.Surname + ' and ' + CONVERT(VARCHAR(10),Projmans.Others) + ' others' as ProjectManagers,

STUFF((
		select  ','+isnull(CONVERT(VARCHAR(10),ta.StaffID),'') from ProjectManagers ta
		where ta.ProjectID=TM.ProjectID
    for xml path('')),1,1,'') as ProjectManagerIDs, --this gave me cancer and it will hurt performance for years to come

STUFF((
    select  ','+isnull(stf.Firstname,'')+' '+isnull(stf.Surname,'')+'~'+isnull(stf.StaffPicture,'') from ProjectManagers ta
left join Staff stf on ta.StaffID=stf.StaffID  
where ta.ProjectID=TM.ProjectID
    for xml path('')),1,1,'') as ManagerWithImages,
tm.EntityContactID,
tm.InvoiceID,
tm.JobTaskID,
tm.JobTaskname,
tm.Jobname,
tm.DevCurrentRate,
tm.Approved,
tm.Billed,
tm.InvoiceNo,
tm.CapturedDate,
tm.Declined,
tm.UniqueGroupID,
tm.TimesheetID,
isnull(prj.ProjectName,'') as ProjectName
,mod.ModuleName,
sf.Firstname,
sf.Surname,
sf.StaffID,
sf.StaffNum,
sf.StaffPicture,
sf.HRLocation,
hrloc.Value HRLocationName,
ent.Company,
ent.AccountNum,
clactlistitem.ClientActivityListID,
clactlistitem.ClientActivityListItemID,
clactlist.GeneralDescription as ClientActivityName,
clactlistitem.Description as ClientActivityItemName,
dev.Notes as Description,
dev.GeneralDescription as ReferenceNo,
lkp.Value as Status,
dev.DevApptStatus,
isnull(prj.ProjectNum,'') as ProjectNum,
prj.DivID as DivisionID,
 div.Value as DivisionName,
 div.value2 as DivisionLogo,
lkpstf.Value as StaffPosition,
lkpstf.LookupID as PositionID,
acstc.StockCode as BillingCode,
rptcat.Value as TimesheetReportCategory,
tm.Location,
ISNULL((select ISNULL(RateAmount,0) from RateCardAmount rc where ISNULL(rc.IsFixedMonthlyRate,0) = 0 AND ISNULL(rc.IsCostToCompany,0) = 0 AND 
ISNULL(rc.IsFixedClientRate,0) = 0 AND ISNULL(rc.IsCostPlusMarkup,0) = 0 AND ISNULL(rc.IsCostPlusValue,0) = 0
AND tm.ProjectID = rc.ProjectID AND tm.ModuleID = rc.ModuleID AND sf.StaffID = rc.ConsultantID
AND (CAST(rc.ValidFrom as date) <= CAST(tm.TimesheetDate as date) AND CAST(rc.ValidTo as date) >= CAST(tm.TimesheetDate as date))),0) as RateAmount,
FORMAT(dev.Date, N'HH:mm') as StartTime,
FORMAT(dev.EndDate, N'HH:mm') as EndTime
from Timesheet tm
join DevAppointment dev
on tm.DevApptID = dev.DevApptID
join Users usr
on dev.ForUserId = usr.UserID
join Staff sf
on usr.StaffID = sf.StaffID
join Projects prj
on tm.ProjectID = prj.ProjectID
 left join  Lookup div
 on prj.DivID = div.LookupID
join Entity ent
on prj.EntityID = ent.EntityID
join Modules mod
on tm.ModuleID = mod.ModuleID
left join AccStock acstc
on mod.StockID = acstc.StockID
join Lookup lkp
on dev.DevApptStatus = lkp.LookupID
left join Lookup lkpstf
on sf.position = lkpstf.LookupID
left join Lookup lkptype
on prj.ProjectTypeID = lkptype.LookupID
left join Lookup rptcat
on mod.TimesheetReportCatID = rptcat.LookupID
left join ClientActivityListItem clactlistitem
on dev.ClientActivityListItemID = clactlistitem.ClientActivityListItemID
left join ClientActivityList clactlist
on clactlistitem.ClientActivityListID = clactlist.ClientActivityListID
left join Lookup hrloc
on sf.HRLocation = hrloc.LookupID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WHERE Class LIKE 'Billing Status' 
UNION ALL SELECT 0, 'Billable' 
UNION ALL SELECT 1, 'Non-Billable'
UNION ALL SELECT 2, 'In Progress'
UNION ALL SELECT 3, 'Overtime'  
UNION ALL SELECT 4, 'Non-Billable, No Cost') billstat
ON tm.NeedInvoice = billstat.LookupID
left join Staff contr
on prj.ControllerID = contr.StaffID

LEFT JOIN (SELECT MAX(StaffID) AS StaffID, projectID FROM ProjectManagers GROUP BY ProjectID) projman
	ON projman.ProjectID= tm.ProjectID
LEFT JOIN (SELECT COUNT(StaffID)  - 1 AS Others , projectID FROM ProjectManagers GROUP BY ProjectID ) Projmans
	On projmans.ProjectID = TM.ProjectID
LEFT JOIN Staff ProjManStaff
	On ProjManStaff.StaffID = projman.StaffID
where lkp.Class='devapptstatus' and sf.isActive='true' and tm.HoursDone is not null
GO