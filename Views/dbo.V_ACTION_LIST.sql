SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   View [dbo].[V_ACTION_LIST]
as
select
a.ActivityID as ActivityID ,
a.DivID as DivisionID,
a.EntityID as EntityID,
a.EntityContactID as EntityContactID,
a.AddedByID as AddedByID,
a.Comments,
a.Subject,
a.ActionSectionID,
a.DateAction as ReminderDate,
a.DateAdded,
a.DateNextAction,
a.UserID,
a.DepartmentID,
dep.Value as Department,
[AssignToIDs] = JSON_VALUE(
							REPLACE(
								(Select _ = CONVERT(varchar,act.AssigneeID) From ActivityAssignee act Where act.ActivityID = a.ActivityID FOR JSON PATH)
								,'"},{"_":"',','),'$[0]._'),
AssignedTo = STUFF((
    SELECT ', ' + ISNULL(usr.FirstName,'') +' '+ ISNULL(usr.Surname,'') FROM ActivityAssignee act join Users usr on act.AssigneeID = usr.UserID
    WHERE act.ActivityID = a.ActivityID
    FOR XML PATH(''), TYPE).value('.[1]', 'nvarchar(max)'), 1, 2, ''),
AssignedToImages = STUFF((
    SELECT ', ' + CONVERT(varchar(50),act.AssigneeID) + '|' + usr.FirstName +' '+ usr.Surname + '~'+ ISNULL(s.StaffPicture,'') FROM ActivityAssignee act left join Users usr on act.AssigneeID = usr.UserID
left join Staff s on usr.StaffID = s.StaffID
    WHERE act.ActivityID = a.ActivityID
    FOR XML PATH(''), TYPE).value('.[1]', 'nvarchar(max)'), 1, 2, ''),
  (usr1.FirstName + ' ' + usr1.Surname) as AddedBy,
  stf1.StaffPicture as AddedByPicture,
  ent.Company as Company,
  (ec.FirstName + ' ' + ec.Surname) as Contact,
  ts.Value as ActivityType,
  isnull(ts.Colour,'#000000') as ActivityTypeColor,
  ts.LookupID as ActivityTypeID,
  t.Value as ActivityOutcome,
t.LookupID as ActivityOutcomeID,
ag.Value as ActionSection,
a.LeadID,
a.DealID,
a.JobID,
a.TicketID,
a.OpportunityID,
a.ProjectID
,ISNULL(lead.LeadName,'') as LeadName,ISNULL(deal.LeadName,'') as DealName,ent.Email as CompanyEmail,
a.LastModifiedDate as LastModifiedDate,
U.FirstName + ' ' + U.Surname AS [ModifiedUser],
S.StaffPicture as ModifiedByPicture,
a.PriorityID,
pr.Value PriorityName,
et.Value as Type,
a.isComplete
from Activity a
join Entity ent
on a.EntityID = ent.EntityID
left join EntityContact ec
on a.EntityContactID = ec.EntityContactID
left join Users usr1
on a.AddedByID = usr1.UserID
left join Staff stf1
on usr1.StaffID = stf1.StaffID
left join Lookup ts
on a.ActivityTypeID = ts.LookupID
left join  Lookup t
on a.ActivityOutcomeID = t.LookupID
left join  Lookup ag
on a.ActionSectionID = ag.LookupID
left join  Lookup pr
on a.PriorityID = pr.LookupID
left join  Lookup dep
on a.DepartmentID = dep.LookupID
LEFt JOIn dbo.LeadDetails AS lead on a.LeadId = lead.LeadID
LEFt JOIn dbo.LeadDetails AS deal on a.DealID = deal.LeadID
Left Join USers U
ON A.LastModifiedBy = U.UserID
left join Staff S
on U.StaffID = S.StaffID
left join Lookup et
on ent.EntityTypeID = et.LookupID
GO