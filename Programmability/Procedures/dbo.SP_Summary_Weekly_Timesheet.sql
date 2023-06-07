SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Summary_Weekly_Timesheet]
(
@FromDate datetime,
@ToDate datetime,
@UserID int,
@ProjectType int,
@ModuleType int
)
as
Begin
select bs.*,sa.Intials,sa.Color into #BillingStatuses from(
select LookupID,Value from Lookup where Class='Billing Status'
Union
Select 0,'Billable'
Union
Select 1,'Non-Billable'
Union
Select 2,'In Progress'
Union
Select 3,'Overtime'
Union
Select 4,'Non-Billable, No Cost')bs
left join StatusAttribute sa on bs.LookupID=sa.ForeignID

select * from (
select tt.TimesheetID,tt.UniqueGroupID,
CASE @ProjectType 
WHEN 1 THEN pr.ProjectName 
WHEN 2 THEN pr.ProjectNum 
WHEN 3 THEN isnull(pr.ProjectNum+ '-','')+ isnull(pr.ProjectName,'')
WHEN 4 THEN CONVERT(varchar, pr.ProjectID)+ isnull(pr.ProjectName,'') END as ProjectName,
(
	CASE
	 WHEN @ModuleType = 1
	 Then RTRIM(LTRIM(ISNULL(md.ModuleName,'')))
	 WHEN @ModuleType = 2
	 Then CONVERT(varchar, md.ModuleID)+ '-'+ RTRIM(LTRIM(isnull(md.ModuleName,'')))
	 End
) as ModuleName,
clactlist.GeneralDescription as ClientActivityName,clactlistitem.Description as ClientActivityItemName,
tt.TimesheetDate,FORMAT(tt.TimesheetDate, 'ddd') [Day],tt.HoursDone,dv.Notes [Description],
dv.GeneralDescription ReferenceNo,bs.Value BillingStatusName,bs.Intials BillingStatusIntials,bs.Color BillingStatusColor,
concat(isnull(dv.Notes,''),iif(isnull(dv.Notes,'')!='' and isnull(dv.GeneralDescription,'')!='','-',''),isnull(dv.GeneralDescription,'')) GeneralDescription 
from Timesheet tt
join DevAppointment dv on tt.DevApptID=dv.DevApptID
join Projects pr on tt.ProjectID=pr.ProjectID
join Modules md on tt.ModuleID=md.ModuleID
left join ClientActivityListItem clactlistitem
on dv.ClientActivityListItemID = clactlistitem.ClientActivityListItemID
left join ClientActivityList clactlist
on clactlistitem.ClientActivityListID = clactlist.ClientActivityListID
left join #BillingStatuses bs on dv.NeedInvoice=bs.LookupID and dv.NeedInvoice is not null
where tt.TimesheetDate>=@FromDate and tt.TimesheetDate<=@ToDate
and tt.DeveloperID=@UserID) tm
order by ProjectName,ModuleName
End
GO