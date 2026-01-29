SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   View [dbo].[V_ENTITYDOCUMENT_LIST]
AS


WITH UserMods (ModuleName,PermissionName) AS (
    SELECT ISNULL(ump.DisplayLabel,ump.Label) as ModuleName,ump.PermissionName
    FROM UserModulePermission ump 
	where ISNULL(ump.IsCRMApp,0) = 0 
	AND ump.PermissionName IN 
	('CRMCompany','MiLeads','MiDeals','MiOpportunities','QUOTE',
	'STAFF','JOBS','PROJECTS','ACTION','TASKS','TICKETREPORT','INVOICE','TIMESHEET',
	'STAFF_ON_BOARDING','DISCIPLINARY','PROJECTORS','MACHINES','TASK_BILLING',
	'MiManufacturing','LMS','FLEET','STAFF_BOOKINGS','LEAVE_MANAGER','PREMISE')
)

select 
endoc.EntityDocumentID,
endoc.EntityID,
ent.Company,
endoc.EntityContactID,
ec.FirstName +' '+ ec.Surname as Contact,
endoc.Name,
endoc.Path,
endoc.Description, 
endoc.DateLinked,
endoc.DocTypeID,
ltype.Value as DocumentType,
ISNULL(ltype.Colour,'#000000') as DocumentTypeColor,
endoc.staffid,
stf.FirstName+' '+stf.Surname as CreatedBy,
stf.StaffPicture,
endoc.DocumentStatus,
st.Value as DocumentStatusName,
ISNULL(st.Colour,'#000000') as DocumentStatusColor,
endoc.PublicID,
endoc.StorageName,
endoc.ImageGroupID,
ig.Value as ImageGroup,
endoc.Approved,
endoc.ExpiryDate,
(select top 1 ModuleName from UserMods
where PermissionName = (CASE WHEN endoc.LeadID IS NOT NULL THEN 'MiLeads'
WHEN endoc.DealID IS NOT NULL THEN 'MiDeals'
WHEN endoc.OpportunityID IS NOT NULL THEN 'MiOpportunities'
WHEN endoc.LinkedCostEstimateDetailID IS NOT NULL THEN 'QUOTE'
WHEN endoc.staffid IS NOT NULL THEN 'STAFF'
WHEN endoc.ProjectID IS NOT NULL AND ISNULL(p.IsJob,0) = 1 THEN 'JOBS'
WHEN endoc.ProjectID IS NOT NULL AND ISNULL(p.IsJob,0) = 0 THEN 'PROJECTS'
WHEN endoc.actionid IS NOT NULL THEN 'ACTION'
WHEN endoc.TicketID IS NOT NULL AND ISNULL(t.IsTask,0) = 1 THEN 'TASKS'
WHEN endoc.TicketID IS NOT NULL AND ISNULL(t.IsTask,0) = 0 THEN 'TICKETREPORT'
WHEN endoc.InvoiceID IS NOT NULL THEN 'INVOICE'
WHEN ISNULL(endoc.IsTimesheetDocument,0) = 1 THEN 'TIMESHEET'
WHEN endoc.OnboardID IS NOT NULL THEN 'STAFF_ON_BOARDING'
WHEN endoc.StaffDisciplinaryID IS NOT NULL THEN 'DISCIPLINARY'
WHEN endoc.LineID IS NOT NULL THEN 'PROJECTORS'
WHEN endoc.MachineID IS NOT NULL THEN 'MACHINES'
WHEN endoc.TaskBillingID IS NOT NULL THEN 'TASK_BILLING'
WHEN endoc.DocID IS NOT NULL THEN 'MiManufacturing'
WHEN endoc.CourseID IS NOT NULL THEN 'LMS'
WHEN endoc.FleetID IS NOT NULL THEN 'FLEET'
WHEN endoc.StaffCalendarID IS NOT NULL OR endoc.StaffBookingDateID IS NOT NULL THEN 'STAFF_BOOKINGS'
WHEN endoc.LeaveID IS NOT NULL THEN 'LEAVE_MANAGER'
WHEN endoc.PremiseID IS NOT NULL THEN 'PREMISE'
WHEN endoc.EntityID IS NOT NULL THEN 'CRMCompany'
ELSE '' END)) as ModuleName
from EntityDocument endoc
left join Entity ent
on endoc.EntityID = ent.EntityID
left join EntityContact ec
on endoc.EntityContactID = ec.EntityContactID
left join Lookup ltype
on  endoc.DocTypeID = ltype.LookupID
left join Lookup st
on  endoc.DocumentStatus = st.LookupID
left join Lookup ig
on  endoc.ImageGroupID = ig.LookupID
left join Staff stf
on endoc.StaffID = stf.StaffID
left join (select ProjectID,ISNULL(isJob,0) as IsJob from Projects) p on endoc.ProjectID = p.ProjectID
left join (select ticketID,ISNULL(IsMiTask,0) as IsTask from Tickets) t on endoc.TicketID = t.ticketID
GO