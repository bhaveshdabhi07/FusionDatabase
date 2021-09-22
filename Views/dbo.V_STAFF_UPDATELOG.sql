SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_STAFF_UPDATELOG]
AS
select stfpen.ID StaffApprovalPendingID,stf.JobDepartment,busunit.Value as BusinessUnit,stf.StaffNum, CONVERT(varchar(10),stf.StaffID) as EncryptedID,
CONVERT(varchar(10),stfpen.ID) as EncryptedRejectedID,stfpen.StaffID,ISNULL(stf.Firstname,'')+' '+ISNULL(stf.Surname,'') as StaffName
,usr.DefaultdivisionID as DivisionID,div.Value as DivisionName,stf.StaffPicture,st.Value as Status
 from  
 (select sp.ID,
 sp.StaffID,
 (CASE 
 WHEN sdp.DetailApprovalID IS NOT NULL THEN sdp.ApprovalStatus
 WHEN scp.ContactApprovalID IS NOT NULL THEN scp.ApprovalStatus
 WHEN shp.HRApprovalID IS NOT NULL THEN shp.ApprovalStatus
 WHEN sbp.BankApprovalID IS NOT NULL THEN sbp.ApprovalStatus
 WHEN sap.AddressApprovalID IS NOT NULL THEN sap.ApprovalStatus
 WHEN sk1p.Kin1ApprovalID IS NOT NULL THEN sk1p.ApprovalStatus
 WHEN sk2p.Kin2ApprovalID IS NOT NULL THEN sk2p.ApprovalStatus
 WHEN smp.ID IS NOT NULL THEN smp.ApprovalStatus
 WHEN sip.ID IS NOT NULL THEN sip.ApprovalStatus
 WHEN ibp.ID IS NOT NULL THEN ibp.ApprovalStatus
 WHEN sdop.StaffDocumentID IS NOT NULL THEN sdop.ApprovalStatus
 WHEN ap.AssetApprovalPendingID IS NOT NULL THEN ap.ApprovalStatus
 END) as StatusID
 from Staff_PendingApproval sp
 left join StaffDetailPendingApproval sdp on sp.ID = sdp.StaffApprovalPendingID
 left join StaffContactPendingApproval scp on sp.ID = scp.StaffApprovalPendingID
 left join StaffHRPendingApproval shp on sp.ID = shp.StaffApprovalPendingID
 left join StaffBankPendingApproval sbp on sp.ID = sbp.StaffApprovalPendingID
 left join StaffAddressPendingApproval sap on sp.ID = sap.StaffApprovalPendingID
 left join StaffKin1PendingApproval sk1p on sp.ID = sk1p.StaffApprovalPendingID
 left join StaffKin2PendingApproval sk2p on sp.ID = sk2p.StaffApprovalPendingID
 left join staffMedical_ApprovalPending smp on sp.ID = smp.StaffApprovalPendingID
 left join StaffInsurance_ApprovalPending sip on sp.ID = sip.StaffApprovalPendingID
 left join InsuranceBeneficiary_ApprovalPending ibp on sp.ID = ibp.StaffApprovalPendingID
 left join StaffDocuments_ApprovalPending sdop on sp.ID = sdop.StaffApprovalPendingID
 left join AccASSET_ApprovalPending ap on sp.ID = ap.StaffApprovalPendingID
 ) stfpen

join Staff  stf
on stfpen.StaffID = stf.StaffID
left join Lookup busunit
on stf.JobDepartment = busunit.LookupID
left join Users usr
on stfpen.StaffID =usr.StaffID
left join Lookup div
on usr.DefaultdivisionID =div.LookupID
left join Lookup st
on stfpen.StatusID =st.LookupID
Where  stf.isActive = 'true' 
GO