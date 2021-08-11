SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create PROCEDURE [dbo].[SP_ClaimReportEmail_Exec] as
--select * from ClaimReport
Insert into  ClaimReport
(
Approval,
DateCreated
,IsExec
)


Select Distinct
ForUserID,
getdate()
,1
from EXPENDITURE_MASTER EM
Left Join Entity E on E.EntityID=EM.ClientID
left join Lookup L on L.lookupID=EM.DivisionID
Left join projects P on P.ProjectID=EM.ProjectID
left join users s on S.Userid=EM.Createdby
LEFT JOIN OnlineClaimApproval LO ON LO.UserID = S.UserID 
LEFT JOIN Users SM ON LO.ForUserID = SM.UserID 
where DocType ='Expense Claim' and DocStatus='Pending'
GO