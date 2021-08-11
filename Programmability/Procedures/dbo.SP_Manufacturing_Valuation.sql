SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacturing_Valuation] (@DocID Bigint, @LineID Bigint)
AS


--Created by : Hal Fynn
--Created date : 2018/11/29 23:25
--Last modified by : dylan auton
--Last modified : 2021/06/29 11:57

/*
DECLARE @DocID as bigint
DECLARE @LineID as bigint
SET @DocID = 311
SET @Lineid = 3242
*/

DECLARE @CurrentRowCount as int
DECLARE @LastRowCount as int
DECLARE @CompTemp as Table
(
LineID bigint,
DocID Bigint,
ComponentOfLineID bigint,
TotalMaterialCost float,
TotalLabourCost float
)

SET @CurrentRowCount = 0
SET @LastRowCount = 0

--Lowest level of manufactured goods
INSERT INTO @CompTemp
SELECT RM.LineID, RM.DocID, MM.ComponentOfLineID , SCV.CalculatedCost , MM.LabourCost  
FROM dbo.fn_Get_Manufactured_Materials(@DocID,@Lineid) RM
LEFT JOIN AccStockControl SC
ON RM.LineID = SC.LineId AND RM.DocID = SC.DocID AND SC.DocType = 'Manufacturing'
LEFT JOIN AccStockControlValuation SCV
ON SC.StockControlID = SCV.StockControlID
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON RM.LineID = MM.LineID
WHERE RM.LineID not in (SELECT isnull(ComponentOfLineID,0) FROM AccMANUFACTURE_MATERIALS where DocID = @DocID )

SET @CurrentRowCount = (SELECT Count(LineID) FROM @CompTemp )

--Loop through all components, calculating the price of the main item above it
WHILE @CurrentRowCount <> @LastRowCount
BEGIN
SET @LastRowCount = (SELECT Count(LineID) FROM @CompTemp )

INSERT INTO @CompTemp
SELECT RM.ComponentOfLineID, RM.Docid, MM.ComponentOfLineID, Sum(isnull(RM.TotalMaterialCost,0)), Sum(isnull(RM.TotalLabourCost,0))  
FROM @CompTemp RM
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON RM.ComponentOfLineID = MM.LineID
WHERE MM.LineID is not null
AND RM.ComponentOfLineID not in (SELECT Lineid FroM @CompTemp )
GROUP BY RM.ComponentOfLineID, RM.DocID, MM.ComponentOfLineID

SET @CurrentRowCount = (SELECT Count(LineID) FROM @CompTemp )

END


--Now update the landed cost of each item:
UPDATE AccStockControl SET
UnitPurchasePriceEx = CASE WHEN SC.Qty > 0 THEN  RM.TotalCost / TotalQtyIN  ELSE null END,
UnitSellingPriceEx = CASE WHEN SC.Qty < 0 THEN  RM.TotalCost / TotalQtyOut  ELSE null END
FROM AccStockControl SC
LEFT JOIN (SELECT ComponentOfLineID, sum(ISNULL(TotalMaterialCost,0) + isnull(TotalLabourCost,0)) as [TotalCost] FROM @CompTemp GROUP BY ComponentOfLineID) RM
ON SC.DocID = @DocID AND SC.LineID = RM.ComponentOfLineID
LEFT JOIN (SELECT
SUM(CASE WHEN Qty > 0 THEN (Qty) ELSE 0 END) as [TotalQtyIN],
SUM(CASE WHEN Qty < 0 THEN (- Qty * Ratio) ELSE 0 END) as [TotalQtyOut],
Lineid, Docid  
FROM AccStockControl
WHERE DocType = 'Manufacturing' AND DocID = @DocID  GROUP BY DocID, LineID ) SS
ON SC.LineID = SS.Lineid
WHERE SC.DocType = 'Manufacturing'
AND RM.ComponentOfLineID is not null

UPDATE AccStockControlValuation  SET
LastUnitPrice  = CASE WHEN SC.Qty > 0 THEN  RM.TotalCost  / TotalQtyIN   ELSE null END,
CalculatedCost  = CASE WHEN SC.Qty < 0 THEN  RM.TotalCost / TotalQtyOut  ELSE null END,
CalculatedUnitCost  = CASE WHEN SC.Qty < 0 THEN  RM.TotalCost / SCV.AdjustQty / TotalQtyOut   ELSE null END
FROM AccStockControlValuation SCV
LEFT JOIN AccStockControl SC
ON SCV.StockControlID = SC.StockControlID
LEFT JOIN (SELECT ComponentOfLineID, sum(ISNULL(TotalMaterialCost,0) + isnull(TotalLabourCost,0)) as [TotalCost] FROM @CompTemp GROUP BY ComponentOfLineID) RM
ON SC.DocID = @DocID AND SC.LineID = RM.ComponentOfLineID
LEFT JOIN (SELECT
SUM(CASE WHEN Qty > 0 THEN (Qty) ELSE 0 END) as [TotalQtyIN],
SUM(CASE WHEN Qty < 0 THEN (- Qty * Ratio) ELSE 0 END) as [TotalQtyOut],
Lineid, Docid  
FROM AccStockControl
WHERE DocType = 'Manufacturing' AND DocID = @DocID  GROUP BY DocID, LineID ) SS
ON SC.LineID = SS.Lineid
WHERE SC.DocType = 'Manufacturing'
AND RM.ComponentOfLineID is not null
GO