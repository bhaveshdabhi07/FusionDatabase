SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_RECURRINGACTION_LIST]

as
select	
ra.RecurringActionID,
ra.EntityID,
 ra.EntityContactID,
e.Company,
ec.FirstName +' '+ ec.Surname as Contact,
 ra.ActionType,
 ra.ActionInterval,
 ra.StartDate,
 ra.EndDate,
 ra.ActionStartTime,
 ra.ActionEndTime,
 ra.ActionForID,
 s.Firstname +' '+s.Surname as ActionFor,
 ra.Subject,
 ra.Descr,
 uu.FirstName+' '+uu.Surname as AddedBy,
 ra.DivisionID,
 ra.Location
  from RecurringActions ra
  left join Entity e on ra.EntityID = e.EntityID
  left join EntityContact ec on ra.EntityContactID = ec.EntityContactID
  left join Staff s on ra.ActionForID = s.StaffID
  left join Users uu on ra.addedbyid = uu.UserID

GO