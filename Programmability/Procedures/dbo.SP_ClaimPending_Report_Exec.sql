SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE  Proc [dbo].[SP_ClaimPending_Report_Exec]

@UserID as bigint
as

Select
DocNo,
isnull(SD.StaffNum,'') as [Emp No.],
ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'')as [Employee],
ISNULL(SM.FirstName,'') + ' ' + ISNULL(SM.Surname,'')as [Senior Approver],
convert(varchar,EM.DateCreated,103) [Date Created],
isnull(E.company,'') as [For Client],
StockCode,
StockDescription as [Claim Description],
Qty,
CostPriceEx as[Unit Price],
isnull(Qty,1)*isnull(CostPriceEx ,0) as [Total Cost],
P.ProjectName as [Project],
isnull(L.value,'')  as [Division],
isnull(B.value,'')  as [Business Unit]
,convert(varchar,EM.ActualClaimDate,103) [Actual Claim Date]
from EXPENDITURE_MASTER EM
Left Join Entity E on E.EntityID=EM.ClientID
left join Lookup L on L.lookupID=EM.DivisionID
Left join projects P on P.ProjectID=EM.ProjectID
left join users s on S.Userid=EM.Createdby
LEFT JOIN OnlineClaimApproval LO ON LO.UserID = S.UserID 
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
Left Join Staff SD on SD.StaffID =S.StaffID 
Left join Lookup B on SD.JobDepartment=B.lookupID
where DocType ='Expense Claim' and DocStatus='Pending'
and LO.ForUserID =@UserID


--select * from OnlineClaimApproval
GO