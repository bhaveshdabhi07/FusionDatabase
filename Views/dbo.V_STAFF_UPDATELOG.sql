SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE     View [dbo].[V_STAFF_UPDATELOG]
AS
select stfpen.ID StaffApprovalPendingID,stf.JobDepartment,busunit.Value as BusinessUnit,stf.StaffNum, CONVERT(varchar(10),stf.StaffID) as EncryptedID,
CONVERT(varchar(10),stfpen.ID) as EncryptedRejectedID,stfpen.StaffID,ISNULL(stf.Firstname,'')+' '+ISNULL(stf.Surname,'') as StaffName
,usr.DefaultdivisionID as DivisionID,div.Value as DivisionName,stf.StaffPicture, ISNULL( stfpen.Status, 'New Requests') as Status,
stf.PaypointID

from  Staff_PendingApproval stfpen
join Staff  stf
on stfpen.StaffID = stf.StaffID
left join Lookup busunit
on stf.JobDepartment = busunit.LookupID
left join Users usr
on stfpen.StaffID =usr.StaffID
left join Lookup div
on usr.DefaultdivisionID =div.LookupID
Where  stf.isActive = 'true'
GO