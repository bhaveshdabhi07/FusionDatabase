SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_SalesPipelineReport]
AS
SELECT Distinct 
	CEM.DocID, --convert(varchar,CEM.DocID) +  case when isnull(CEM.RevisedToDoc,0) = 0 then '##LatestRev' Else ''END as [DocID],
	left('00000000', 8- len(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + 
		convert(varchar,CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [Doc. No.],
	CEM.Revision,
	D.Value as [Division],
	case isnull(CEM.UseEC, 0) When 1 then isnull(EC.AccountNum,EC.EntityContactID) Else isnull(E.Accountnum,E.EntityID) END as [Account],
	case isnull(CEM.UseEC, 0) When 1 then EC.Client ELSE E.Company END as [Client], 
	CASE WHEN ISNULL(CEM.AttentionOF,0) = 0 THEN  EE.Email ELSE ECC.Email END as [Email],
	EAR.Region as [Province],
	Att.[Attn.], LLF.Value as [Lead From],
	SR.[Sales Consultant],
	ls2.value as [Ext. Sales Consultant],
	Convert(Varchar, CEM.DateCreated,111) as [Created],
	Convert(Varchar, CEM.PipelineLastDate,111) as [Last Contacted],
	Convert(Varchar, CEM.PipelineNextDate,111) as [Next Contact],
	LPP.Value as [Probability],
	CEM.DocStatus as [Status],
	LLR.Value as [Outcome],
	CAST(isnull([Quoted Amount Ex.],0) as MONEY ) as [Quoted Amount Ex.],
	CAST( isnull([Quoted Amount Incl.],0) as MONEY) as [Quoted Amount Incl.],
	CAST(isnull([Accepted Amount Ex.],0)as MONEY) as  [Accepted Amount Ex.],
	CAST(isnull([Accepted Amount Incl.],0) as MONEY) as [Accepted Amount Incl.],
	YEAR( CEM.DateCreated) as [Year],
	DATENAME(MONTH,  CEM.DateCreated) as [Month],
	DATENAME(MONTH, expectedOrder) + ' ' + CONVERT(VARCHAR, YEAR(expectedOrder)) as [Expected Order Date]
FROM Cost_Estimate_Master CEM WITH(NOLOCK)
LEFT JOIN Lookup D WITH(NOLOCK)  ON CEM.DivisionID = D.LookupID
LEFT JOIN (SELECT Company, EntityID, salesconsid, AccountNum, Email FROM Entity WITH(NOLOCK)) E ON CEM.Entityid = E.Entityid AND isnull(CEM.UseEC,0) = 0
LEFT JOIN (SELECT EntityID, Max(EntityAddressID) as [EntityAddressID] FROM EntityAddress WITH(NOLOCK) where AddressType like '%physical%' Group by Entityid ) EA ON CEM.Entityid = EA.EntityID
LEFT JOIN (SELECT EntityAddressID, Region FROM EntityAddress WITH(NOLOCK)) EAR ON EA.EntityAddressID = EAR.EntityAddressID
LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(surname,'') as [Client], Email, EntityContactID,SalesConsID, AccountNum FROM EntityContact WITH(NOLOCK)) EC ON CEM.Entityid = EC.EntityContactid AND isnull(CEM.UseEC,0) = 1
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Created By], UserID From Users WITH(NOLOCK)) U ON CEM.CreatedBy = U.UserID
LEFT JOIN (SELECT DocID, Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Quoted Amount Ex.],sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1)) as [Quoted Amount Incl.] FROM Cost_Estimate_Detail CED WITH(NOLOCK) WHERE isnull(componentOfLineID,0) = 0   Group By DocID) CED ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Sales Consultant], StaffID From Users WITH(NOLOCK)) SR ON CEM.SalesRepID = SR.StaffID
LEFT JOIN (SELECT Entitycontactid, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Attn.], Email FROM  EntityContact WITH(NOLOCK)) Att on Att.EntityContactid = CEM.AttentionOf
LEFT JOIN Lookup ls2 WITH(NOLOCK) on ls2.lookupid = E.salesconsid
LEFT JOIN EntityGroup g WITH(NOLOCK) on g.EntityID = E.EntityID
LEFT JOIN Lookup LPS WITH(NOLOCK) ON LPS.Lookupid = CEM.PipelineStatus --CASE WHEN isnull(CEM.Revision,0) > 0 then (SELECT PipelineStatus FROM Cost_Estimate_Master Where DocID = CEM.PreviousDocID) ELSE CEM.PipelineStatus END 
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'PipelineProbability') LPP ON CEM.PipelineProbability = LPP.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'LeadFrom') LLF ON CEM.PipelineLeadFromId = LLF.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'SalesRejectionReason') LLR ON CEM.PipelineReasonID = LLR.Lookupid
LEFT JOIN (SELECT EntityContactID, Email FROM EntityContact) ECC ON ECC.EntityCOntactID = CEM.AttentionOF
LEFT JOIN (SELECT EntityID, Email FROM Entity) EE ON EE.EntityID = CEM.EntityID
LEFT JOIN (
		SELECT MAX(DM.CEDOCID) as [CEDocID], MAX(DM.DocID) as [DocID], Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Accepted Amount Ex.], sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1))  as [Accepted Amount Incl.] FROM DEBTOR_DETAIL  DD WITH(NOLOCK)
		LEFT JOIN (SELECT DocID, DocStatus, DateCompleted,CEDOCID FROM DEBTOR_MASTER WITH(NOLOCK) WHERE DocStatus <> 'Rejected' and DocType in ('Quote', 'Sales Order')) DM ON DD.DocID = DM.DocID
        	LEFT JOIN (SELECT DocID, StockID, max(GroupName) as [GroupName] FROM Cost_Estimate_Detail WITH(NOLOCK) Group By StockID, DocID) CED ON DD.StockID = CED.StockID AND DM.CEDocID = CED.DocID 
		WHERE DD.StockId > 0 
		AND isnull(DD.ComponentOfLineID,0) = 0
		GROUP BY (DM.CEDOCID)
            ) DD ON CEM.DocID = DD.CEDocID
LEFT JOIN (SELECT DocID, StockID FROM COST_ESTIMATE_DETAIL WITH(NOLOCK)) CEDS ON CEM.DocID = CEDS.DocID
LEFT JOIN (SELECT DocID, StockID FROM DEBTOR_DETAIL WITH(NOLOCK)) DDS ON DD.DocID = DDS.DocID
LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) CSTK  ON CEDS.StockID = CStk.StockID
LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) DSTK  ON DDS.StockID = DStk.StockID
WHERE  (isnull(CEM.RevisedtoDoc,0) = 0  ) 
--{where}

--{order}

GO