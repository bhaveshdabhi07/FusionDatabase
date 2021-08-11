SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_OnlineQuotes]
AS
Select   ROW_NUMBER() OVER (ORDER BY CEM.DocID) AS [Key],  CEM.DocID AS DocNo, E.Company AS Client, CEM.DocStatus AS Status, U.FirstName + ' ' + U.Surname AS SalesRep, CONVERT(varchar(10),CEM.DateCreated,111) AS DocDate, 
SUM(CED.PriceEx) AS TotalExcl, SUM(CED.PriceEx + ( CED.PriceEx * (CED.Tax / 100))) AS TotalIncl, CEM.EntityID AS EntityID

from COST_ESTIMATE_MASTER CEM
LEFT JOIN Entity E
on CEM.EntityID = E.EntityID
LEFT JOIN Users U
on CEM.SalesRepID = U.UserID
LEFT JOIN COST_ESTIMATE_DETAIL CED
ON CED.DocID = CEM.DocID

GROUP BY CEM.DocID, E.Company, CEM.DocStatus, U.FirstName + ' ' + U.Surname , CONVERT(varchar(10),CEM.DateCreated,111), CEM.EntityID

GO