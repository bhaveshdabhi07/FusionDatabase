SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_DEVAPPOINTMENT_LIST]
as 
select dev.DevApptID,
dev.CreateUserId,
dev.ForUserId,
dev.EntityID,
dev.EntityContactID,
dev.Date,
dev.EndDate,
dev.ProjectID,
dev.ModuleID,
dev.Notes,
dev.DevApptStatus,
devstat.Value as Status,
dev.UniqueGroupID,
dev.Completed,
dev.GeneralDescription,
tm.NeedInvoice,
dev.ClientActivityListItemID,
clactitm.ClientActivityListID 
from DevAppointment dev
join Timesheet tm
on dev.DevApptID = tm.DevApptID
left join ClientActivityListItem clactitm
on dev.ClientActivityListItemID = clactitm.ClientActivityListItemID
left join ClientActivityList clact
on clactitm.ClientActivityListID =clact.ClientActivityListID
join Lookup devstat
on dev.DevApptStatus = devstat.LookupID
GO