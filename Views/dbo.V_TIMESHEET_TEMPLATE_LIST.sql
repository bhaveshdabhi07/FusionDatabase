SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   View [dbo].[V_TIMESHEET_TEMPLATE_LIST] as
select distinct
TimesheetTemplateID = tmtp.TimesheetTemplateID,
tmtp.EntityID,
tmtp.ProjectID,
tmtp.ModuleID,
tmtp.Description,
tmtp.UserID,
isnull(usrs.FirstName,'')+' '+isnull(usrs.Surname,'') Username,
stf.StaffPicture,
ISNULL(LEFT(usrs.FirstName, 1), '') + ISNULL(LEFT(usrs.Surname, 1), '') AS Initials,
tmtp.ReferenceNo,
prj.ProjectName,
mod.ModuleName,
prj.ProjectNum,
tmtp.NeedInvoice,
tmtp.ClientActivityListID,
tmtp.ClientActivityListItemID,
 clnactlst.GeneralDescription as TaskName,
 clnactlstitm.Description as SubTaskName,
 prj.UseDates as ProjUseDates,
 prj.IsInActive as IsInActive,
 prj.IsComplete as IsComplete,
 mod.UseDates as ModUseDates,
 prj.DateStart as ProjDateStart,
 prj.DateEnd as ProjDateEnd,
 mod.StartDate as ModStartDate,
 mod.EndDate as ModEndDate,
  modass.StartDate as ModAssStartDate,
 modass.EndDate as ModAssEndDate,
 usrs.StaffID as ModUserID,
 prj.IsInActive as ProjectStatus,
 mod.IsActive as ModuleStatus,
 mod.TMcomRequired as TMcomRequired,
 mod.TMrefRequired as TMrefRequired,
 prj.BillingStatusID,
 prj.isBillable,
 tmtp.IsDefault,
 mod.DisableBillingStatus
 from TimesheetTemplate tmtp
join  Projects prj
on tmtp.ProjectID = prj.ProjectID
join Modules mod
on tmtp.ModuleID = mod.ModuleID
left join Users usrs
on tmtp.UserID = usrs.UserId
left join Staff stf
on usrs.StaffID = stf.StaffID
left join ModuleAssignees modass
on mod.ModuleID = modass.ModuleID and modass.StaffID =  usrs.StaffID
left join ClientActivityList clnactlst
on tmtp.ClientActivityListID = clnactlst.ClientActivityListID
left join ClientActivityListItem clnactlstitm 
on tmtp.ClientActivityListItemID = clnactlstitm.ClientActivityListItemID
GO