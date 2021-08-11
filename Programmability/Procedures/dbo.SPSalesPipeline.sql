SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SPSalesPipeline] (@StartDate datetime, @EndDate datetime, @DivisionId INT = 0, @SalesRepId INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME
As

--Modified by : Bhavesh Dabhi
--Last modified : 2017/08/23 11:00 AM
--Comments      :   Solve UserIds Issue.(Get all UserIds in comma seperated string which was stored in varchar(max).But varchar(max) not allow more than 8000 character))  

Begin

SELECT Distinct
isnull(Count(*),0) as Total
,CEM.DocStatus
FROM Cost_Estimate_Master CEM WITH(NOLOCK)
LEFT JOIN Lookup D WITH(NOLOCK)  ON CEM.DivisionID = D.LookupID
LEFT JOIN (SELECT Company, EntityID, salesconsid, AccountNum, Email,Switchboard FROM Entity WITH(NOLOCK)) E ON CEM.Entityid = E.Entityid AND isnull(CEM.UseEC,0) = 0
LEFT JOIN (SELECT EntityID, Max(EntityAddressID) as [EntityAddressID] FROM EntityAddress WITH(NOLOCK) where AddressType like '%physical%' Group by Entityid ) EA ON CEM.Entityid = EA.EntityID
LEFT JOIN (SELECT EntityAddressID, Region FROM EntityAddress WITH(NOLOCK)) EAR ON EA.EntityAddressID = EAR.EntityAddressID
LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(surname,'') as [Client], Email, EntityContactID,SalesConsID, AccountNum, EntityID FROM EntityContact WITH(NOLOCK)) EC ON CEM.Entityid = EC.EntityContactid AND isnull(CEM.UseEC,0) = 1
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Created By], UserID From Users WITH(NOLOCK)) U ON CEM.CreatedBy = U.UserID
LEFT JOIN (SELECT DocID, Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Quoted Amount Ex.],sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1)) as [Quoted Amount Incl.] FROM Cost_Estimate_Detail CED WITH(NOLOCK) WHERE isnull(componentOfLineID,0) = 0    Group By DocID) CED ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Sales Consultant], UserID From Users WITH(NOLOCK)) SR ON CEM.SalesRepID = SR.UserID
LEFT JOIN (SELECT Entitycontactid, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Attn.], Email,Cell as [Cell],Phone1 as [Tel] FROM  EntityContact WITH(NOLOCK)) Att on Att.EntityContactid = CEM.AttentionOf
LEFT JOIN Lookup ls2 WITH(NOLOCK) on ls2.lookupid = E.salesconsid
--LEFT JOIN EntityGroup g WITH(NOLOCK) on g.EntityID = E.EntityID
LEFT JOIN Lookup LPS WITH(NOLOCK) ON LPS.Lookupid = CEM.PipelineStatus --CASE WHEN isnull(CEM.Revision,0) > 0 then (SELECT PipelineStatus FROM Cost_Estimate_Master Where DocID = CEM.PreviousDocID) ELSE CEM.PipelineStatus END
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'PipelineProbability') LPP ON CEM.PipelineProbability = LPP.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'LeadFrom') LLF ON CEM.PipelineLeadFromId = LLF.Lookupid
LEFT JOIN (SELECT * FROM Lookup WITH(NOLOCK) where class = 'SalesRejectionReason') LLR ON CEM.PipelineReasonID = LLR.Lookupid
LEFT JOIN (SELECT EntityContactID, Email FROM EntityContact) ECC ON ECC.EntityCOntactID = CEM.AttentionOF
LEFT JOIN (SELECT EntityID, Email FROM Entity) EE ON EE.EntityID = CEM.EntityID
LEFT JOIN (SELECT MAX(DM.CEDOCID) as [CEDocID], MAX(DM.DocID) as [DocID], Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Accepted Amount Ex.], sum((PriceEx * qty * ((100 - isnull(discperc,0)) /100)) * (TAX /100 + 1))  as [Accepted Amount Incl.] FROM DEBTOR_DETAIL  DD WITH(NOLOCK)
LEFT JOIN (SELECT DocID, DocStatus, DateCompleted,CEDOCID FROM DEBTOR_MASTER WITH(NOLOCK) WHERE DocStatus <> 'Rejected' and DocType in ('Quote', 'Sales Order')) DM ON DD.DocID = DM.DocID
         LEFT JOIN (SELECT DocID, StockID, max(GroupName) as [GroupName] FROM Cost_Estimate_Detail WITH(NOLOCK) Group By StockID, DocID) CED ON DD.StockID = CED.StockID AND DM.CEDocID = CED.DocID
WHERE DD.StockId > 0  
AND isnull(DD.ComponentOfLineID,0) = 0
GROUP BY (DM.CEDOCID)
            ) DD ON CEM.DocID = DD.CEDocID
--LEFT JOIN (SELECT DocID, StockID FROM COST_ESTIMATE_DETAIL WITH(NOLOCK)) CEDS ON CEM.DocID = CEDS.DocID
LEFT JOIN (SELECT DocID, StockID FROM DEBTOR_DETAIL WITH(NOLOCK)) DDS ON DD.DocID = DDS.DocID
--LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) CSTK  ON CEDS.StockID = CStk.StockID
LEFT JOIN (SELECT StockID, StockType FROM AccStock WITH(NOLOCK)) DSTK  ON DDS.StockID = DStk.StockID

LEFT JOIN (select UserID,StaffID from Users) UU
ON CEM.SalesRepID = UU.UserID
LEFT JOIN Staff s ON s.StaffID = UU.StaffID
where CAST(CEM.DateCreated as DATE) between CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
Group by CEM.DocStatus

End
GO