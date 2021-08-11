SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Create_Purchase_Order_From_Quote] (@CEDocID bigint,@UserID bigint)
AS


--Created by	:	Dylan Auton
--Created date	:	2018/02/10 11:30
--Last modified	:	2018/02/10 11:30


/*
DECLARE @CEDocID as Integer
SET @CEDocID = 76532

DECLARE @UserID as Integer
SET @UserID = 1
*/


DECLARE @DateCreated as DateTime
SET @DateCreated = CONVERT(VARCHAR,GETDATE(),111)


INSERT INTO CREDITOR_MASTER(CreatedBy, LastUpdated, Datecreated, entityID, DocType, DocStatus, SalesRepID, ProjectID, DivisionID, Currency, ROE, TaxTypeID, Tax, CEDocID)
SELECT DISTINCT
@UserID,
@DateCreated,
@DateCreated,
CED.SupplierID,
'Purchase Order',
'Open',
@UserID,
CEM.ProjectID,
CEM.DivisionID,
ISNULL(ER.Currency,ERD.Currency),
ER.Rate,
E.TaxTypeID,
ATT.TaxPercentage,
CEM.DocID
FROM COST_ESTIMATE_MASTER CEM
LEFT JOIN COST_ESTIMATE_DETAIL CED
ON CED.DocID = CEM.DocID
LEFT JOIN Entity E
ON E.EntityID = CED.SupplierID
LEFT JOIN AccTaxType ATT
ON ATT.TaxTypeID = E.TaxTypeID
LEFT JOIN ExchangeRates ER
ON ER.ExchangeRateID = E.Currency 
LEFT JOIN ExchangeRates ERD
ON ERD.IsDefault = 1
WHERE CEM.DocID = @CEDocID
AND E.EntityID IS NOT NULL
AND ISNULL(E.IsSupplier,0) = 1 


INSERT INTO CREDITOR_DETAIL(DocID, StockID, stockCode, stockDescription, QTY, DiscPerc, PriceEx, PriceCategoryID, TaxTypeID, tax, Comments, ContainerID, GroupName, rank, ClientID, ProjectID, DivisionID, ReportCategoryID, ShippingDocID)
SELECT DISTINCT
CM.DocID,
ACS.stockID,
ACS.StockCode,
ACS.StockDescription,
(CED.QTY - [inStock])/SoldByToPurchasedByRatio,
0,
CED.PriceEx / CM.ROE,
CED.PriceCategoryID,
CED.TaxTypeID,
CED.Tax,
CED.Comments,
CED.ContainerID,
CED.GroupName,
CED.Rank,
CM.EntityID,
CED.ProjectID,
CED.DivisionID,
CED.ReportCategoryID,
CED.ShippingDocID 
FROM COST_ESTIMATE_MASTER CEM
LEFT JOIN COST_ESTIMATE_DETAIL CED
ON CEM.DocID = CED.DocID
LEFT JOIN CREDITOR_MASTER CM
ON CM.DateCreated = @DateCreated
AND CM.CEDocID = @CEDocID
AND CM.CreatedBy = @UserID
AND CM.entityID = CED.SupplierID
LEFT JOIN AccStock ACS
ON ACS.StockID = CED.StockID
LEFT JOIN (SELECT isnull(sum(Qty * Ratio),0) as [inStock], StockID FROM AccStockControl Group By StockID) SC 
ON CED.StockID = SC.Stockid 

WHERE CEM.DocID = @CEDocID
AND (CED.QTY - [inStock]) > 0
AND isnull(ACS.IsTangible,0) = 1
AND CM.DocID IS NOT NULL
GO