SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create VIEW [dbo].[V_TIMESHEETDOCUMENT]
AS
select dt.TimesheetDocumentID,dt.StartDate,dt.EndDate,dt.CreatedDate,dt.DocumentFile,dt.UserID,usr.FirstName,usr.Surname,usr.DefaultdivisionID,lkdiv.Value as Division,stf.JobDepartment as BusinessUnitID,lkbu.Value as BusinessUnit from  TimesheetDocument dt
join Users usr
on dt.UserID = usr.UserID
join Staff stf
on usr.StaffID = stf.StaffID
left join Lookup lkdiv
on usr.DefaultdivisionID = lkdiv.LookupID
left join Lookup lkbu
on stf.JobDepartment = lkbu.LookupID

GO