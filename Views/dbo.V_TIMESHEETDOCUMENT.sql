SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_TIMESHEETDOCUMENT]
AS
select dt.EntityDocumentID,dt.StartDate,dt.EndDate,dt.DateLinked CreatedDate,dt.Name DocumentFile,
usr.UserID,usr.FirstName,usr.Surname,usr.DefaultdivisionID,lkdiv.Value as Division,
stf.JobDepartment as BusinessUnitID,lkbu.Value as BusinessUnit 
from  EntityDocument dt
join Staff stf
on dt.staffid = stf.StaffID
join Users usr
on stf.StaffID = usr.StaffID
left join Lookup lkdiv
on usr.DefaultdivisionID = lkdiv.LookupID
left join Lookup lkbu
on stf.JobDepartment = lkbu.LookupID
where IsTimesheet=1
GO