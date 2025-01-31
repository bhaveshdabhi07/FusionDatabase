SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_GetMessages_Details_MiDetail]
(
	@StaffID Int,
	@IsDetailApprover bit,
	@Type int,
	@UserID int,
	@RoleID int
)
as

--Created by	:      
--Created date       :      
--Last modified by   :      Bhavesh Dabhi
--Last modified      :      2025/01/29 12:30

Begin

select SPA.ID StaffApprovalPendingID,
S.JobDepartment,
busunit.Value as BusinessUnit,
S.StaffNum,
CONVERT(varchar(10),S.StaffID) as EncryptedID,
CONVERT(varchar(10),SPA.ID) as EncryptedRejectedID,
S.StaffID,
ISNULL(S.Firstname,'')+' '+ISNULL(S.Surname,'') as StaffName,
usr.DefaultdivisionID as DivisionID,
div.Value as DivisionName,
S.StaffPicture, 
ISNULL( SPA.Status, 'New Requests') as Status,
(select StatusColor from StatusViewColumn where ClassType = 'StaffApprovalStatus' AND isListStatus = 1 AND StatusID = SPA.StatusID AND (UserID = @UserID OR RoleID = @RoleID)) as [StatusColor]
from   
(
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffDetailPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffContactPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffHRPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffBankPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffAddressPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffKin1PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffKin2PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  staffMedical_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffInsurance_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  InsuranceBeneficiary_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  StaffDocuments_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.ID, spa.StaffID,sas.Value as Status, sdp.ApprovalStatus as StatusID
FROM  AccASSET_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and ((@Type = 1 AND (Value='Pending' or Value='WIP – Pending')) OR (@Type = 2 AND Value='Rejected'))) sas
on sdp.ApprovalStatus=sas.LookupID
)as SPA
JOIN Staff S
ON S.StaffID = SPA.StaffID
left join Lookup busunit
on S.JobDepartment = busunit.LookupID
left join Users usr
on SPA.StaffID =usr.StaffID
left join Lookup div
on usr.DefaultdivisionID =div.LookupID
WHERE isnull(S.IsActive,1) = 1
and (@IsDetailApprover=1 or (@IsDetailApprover=0 and S.StaffID=@StaffID))
END
GO