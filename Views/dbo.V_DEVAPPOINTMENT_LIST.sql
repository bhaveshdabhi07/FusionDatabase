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
dev.ClientActivityListID, 
dev.ClientActivityListItemID
from DevAppointment dev
join Timesheet tm
on dev.DevApptID = tm.DevApptID
join Lookup devstat
on dev.DevApptStatus = devstat.LookupID
GO