SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE view [dbo].[vw_Contract_Doc_Required]
as
Select 
ContractDocID
,Company	
,Contract	
,Document	
,RequiredNo	
,RequiredNo-Provided as [Provided]
,Provided as [Pending]
from ContractsDoc 
Contract_report
GO