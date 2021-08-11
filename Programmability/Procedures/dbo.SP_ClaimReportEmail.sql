SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_ClaimReportEmail] as
--select * from ClaimReport
Insert into  ClaimReport
(
Approval,
DateCreated

)


select Distinct 
ClaimAppr1
,getdate()
from Staff where isActive =1
and isnull(ClaimAppr1,0)>0
and isnull(ClaimAppr1,0) in (Select  Appr1 from EXPENDITURE_MASTER 
where DocType ='Expense Claim' and DocStatus='Pending')
GO