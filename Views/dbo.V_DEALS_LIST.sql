SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_DEALS_LIST]
AS
SELECT ROW_NUMBER() OVER (ORDER BY LD.LeadID) AS [Key], LD.LeadID AS LeadID, EN.Company, EC.FirstName AS Firstname, EC.Surname, LD.Qty as Qty, LD.DateCreated, L.Value AS Status, Probability.Value AS Probability, 
LD.InitialAmount AS Value, EN.EntityID AS EntityID, EC.EntityContactID AS EntityContactID, L.LookupID AS StatusID, Probability.LookupID AS ProbabilityID, LD.LeadFromID AS LeadFromID, LF.Value AS LeadFromName, 
LD.SalesConsID AS SalesRepID, SALREP.FirstName + ' ' + SALREP.Surname AS SalesRepname, EC.JobTitle AS JobTitle, JD.Value AS JobTileName, EC.Email AS Email, LD.DivisionID AS DivisionID, 
EC.IndustryID AS IndustryID, IND.Value AS IndustryName, EC.Cell AS Cell, EC.Phone1 AS Tel, CONVERT(bit, 'false') AS isExpired, LD.Sales_Region AS Region, LD.ProductTypes AS ProductType, LD.Products AS Products, REG.Value AS RegionName, CONVERT(bit,'false') as isNoteCaptured ,
LD.EntityTypeID,typ.Value as EntityType,LD.EntitySubTypeID,styp.Value as EntitySubType,LD.ABCCatID,CEM.DocID,CEM.QuoteType
, LD.LeadName,LD.Notes
,DATEDIFF(day,ISNULL((select top 1 [Date] from LeadStatusLog ls
-- DealStatus_Log ls 
-- where ls.DealID = LD.LeadID 
where ls.LeadID = LD.LeadID 
order by [Date] desc),GetDate()),GetDate()) as DaysInStatus,
    (SELECT        STUFF
                                    ((SELECT DISTINCT ', ' + StockDescription
                                        FROM            AccStock
                                        WHERE        StockID IN
                                                                     (SELECT        Split.a.value('.', 'VARCHAR(100)') AS CVS
                                                                       FROM            (SELECT        CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.', 
                                                                 'NVARCHAR(MAX)'), 1, 2, '')) ProductList, LD.ExpectedCloseDate, EN.Email as CompanyEmail
      FROM            dbo.LeadDetails AS LD LEFT OUTER JOIN
                                dbo.Entity AS EN ON LD.EntityID = EN.EntityID LEFT OUTER JOIN
                                dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID LEFT OUTER JOIN
                                dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID LEFT OUTER JOIN
                                dbo.Lookup AS L ON LD.StatusID = L.LookupID LEFT OUTER JOIN
                                dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID LEFT OUTER JOIN
                                dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID LEFT OUTER JOIN
                                dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID LEFT OUTER JOIN
								dbo.Lookup AS REG ON LD.Sales_Region = REG.LookupID LEFT OUTER JOIN
                                dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID LEFT OUTER JOIN
								dbo.COST_ESTIMATE_MASTER AS CEM ON LD.LeadID = CEM.PipelineLeadFromId
								LEFT OUTER JOIN
								dbo.Lookup AS typ ON LD.EntityTypeID = typ.LookupID
								LEFT OUTER JOIN
								dbo.Lookup AS styp ON LD.EntitySubTypeID = styp.LookupID
								
where LD.isDeal = 'true'
GO