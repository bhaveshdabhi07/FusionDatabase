SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[V_SalesPipeline]
as 

SELECT * 
FROM (  SELECT  DISTINCT SP.PipelineID ,SP.UserID , SP.areaID ,SP.LeadFromId  ,SP.EntityID ,SP.EntityContactID ,E.Company, EC.[ContactName],U.[SalesConsultant],LES.Value as [ExternalSalesConsultant], LA.Value as [Area], LL.Value as [LeadFrom],   convert(varchar, DateAdded,103) as [DateAdded], isnull(Probability,'') as [Probability], sp.Status, SP.Outcome  ,SP.CEDocID as [QuoteNo],  (SELECT Currency From ExchangeRates where isdefault = 1) + convert(varchar,Cast((isnull(PDQA.Amount,0)) * isnull(CM.ROE,1) as money),1) as [AmountQuoted],  
(SELECT Currency From ExchangeRates where isdefault = 1) + Convert(varchar,Cast((isnull(PDAA.Amount,0)) * isnull(CM.ROE,1) as money),1) as [AmountAccepted],  convert(varchar,SP.DateAccepted,103) as [DateAccepted],  convert(varchar,LastDate,103) As [LastContactDate]
, convert(varchar,NextDate,103) As [NextContactDate],City,Province,Country  

FROM SalesPipeline SP 
 LEFT JOIN (SELECT EntityID, Company,SalesConsID  ,  (select top 1 city from entityaddress ea where ea.entityid = entity.entityid) as City, 
  (select top 1 country from entityaddress ea where ea.entityid = entity.entityid) as Country,
    (select top 1 region from entityaddress ea where ea.entityid = entity.entityid) as Province  
        FROM Entity) E  ON SP.Entityid = E.Entityid 
         LEFT JOIN (SELECT LookupID, Value FROM Lookup) LES  ON E.SalesConsID  = LES.Lookupid  
         LEFT JOIN (SELECT EntityContactID, isnull(Firstname,'') + ' ' + isnull(surname,'')  as [ContactName] 
         From EntityContact) EC  ON SP.EntityContactID = EC.EntityContactID  
         LEFT JOIN  (SELECT * FROM Lookup) LA  ON SP.areaid = LA.lookupid  
         LEFT JOIN  (SELECT * FROM Lookup) LC  ON SP.areaid = LC.lookupid  
         LEFT JOIN (SELECT * FROM Lookup) LL   ON SP.LeadFromID = LL.LookupID  
         LEFT JOIN (SELECT PipeLineID,ProductID,GroupName FROM SalesPipelineDetailQuoted Group by PipeLineID,ProductID,GroupName) PDQ  ON SP.Pipelineid = pdq.Pipelineid  
         LEFT JOIN (SELECT  PipeLineID,ProductID,GroupName FROM SalesPipelineDetailAccepted  Group by PipeLineID,ProductID,GroupName) PDA  ON SP.Pipelineid = pda.Pipelineid  
         LEFT JOIN (SELECT PipeLineID,sum(Amount) as [Amount], Sum(Units) as [Units]  FROM SalesPipelineDetailQuoted  Group by PipeLineID) PDQA  ON SP.Pipelineid = pdqA.Pipelineid  
         LEFT JOIN (SELECT  PipeLineID,sum(Amount) as [Amount], Sum(Units) as [Units]  FROM SalesPipelineDetailAccepted  Group by PipeLineID) PDAA  ON SP.Pipelineid = pdaA.Pipelineid  
         LEFT JOIN (SELECT StockID, StockType From AccStock) STK   ON (PDQ.ProductID = STK.StockID  OR PDA.ProductID = STK.StockID)  
         LEFT JOIN (SELECT DocID, ROE FROM COST_ESTIMATE_MASTER) CM  ON SP.CEDocID = CM.DocID  
         LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SalesConsultant] From Users) U  ON SP.UserID = U.StaffID     ) A        
GO