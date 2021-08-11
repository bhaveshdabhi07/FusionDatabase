SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_TabletAPP_GetAccStockItems]

AS

-------------------------------------------------------------------------------------------------------------------------------------
--created by   : ????
--created date : ????
--modified by  : dylan auton
--modified date: 2020/07/17
-------------------------------------------------------------------------------------------------------------------------------------


SELECT
STK.StockID as [stock_id],
STK.StockCode as [code],
STK.StockDescription as [description],
STK.TaxTypeID as [tax_type_id],
STK.Barcode as [barcode],
STK.Additional1 as [additional],
T.TaxPercentage as [tax_perc],
ISNULL(SP.PriceCategoryID,'') as [PriceCategoryID]
FROM AccSTOCK STK
LEFT JOIN accTaxType T
ON T.TaxTypeID = STK.TaxTypeID
LEFT JOIN (SELECT MAX(StockPriceID) AS StockPriceID, StockID FROM AccStockPrice WHERE ISNULL(PriceCategoryID,0) <> 0 GROUP BY StockID) SPM
ON SPM.StockId = STK.StockID
LEFT JOIN AccStockPrice SP
ON SPM.StockPriceID = SP.StockPriceID
--dylan, what did this actually do, its not in the select?
--LEFT JOIN Lookup L
--ON L.Class = 'PriceCategory'
--AND L.IsDefault = 1
--LEFT JOIN Lookup L1
--ON L.Class = 'PriceCategory'


GO