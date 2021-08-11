SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_JobStockDispatch]
(@DocID bigint)
AS

--Created by: Freddy Schlechter
--Created date: 2021/03/24 09:00
--Last modified by: Freddy Schlechter
--Last modified: 2021/03/24 09:00
--Comments: 

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--DECLARE @DocID int = 41764
DECLARE @Error as varchar(8000)
DECLARE @ValidPeriod as Integer

DECLARE @DateCompleted datetime = GetDate()


DECLARE @DispatchStock bit = (Select Selected From CRMSetup where Variable = 'NoDispatchOnJob')

IF (@DispatchStock = 0)
BEGIN
--Check for any serial numbers scanned directly to the DEBTOR_DETAIL table and add them to AccStockControl if they don't already exist
INSERT INTO AccStockControl ( StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy,Ratio, UnitSellingPriceEx, UnitPurchasePriceEx, DivisionID, ContainerID, ReportCategoryID, ProjectID, StockBatchID,SerialNumber )
SELECT DD.StockID, DD.DocID, 'Job', DD.LineID, @DateCompleted,  
(-1) * DD.QTY / STK.SoldByToPurchasedByRatio, STK.PurchasedBy, STK.SoldBy, STK.SoldByToPurchasedByRatio,
DD.PriceEx * STK.SoldByToPurchasedByRatio,
DD.CostPriceEx * STK.SoldByToPurchasedByRatio,
DM.DivID,  DD.ContainerID, DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID), DD.StockBatchID,
DD.SerialNumber
FROM Job_Stock DD
LEFT JOIN Projects DM
ON DD.DocID = DM.ProjectID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN AccStockControl SCDD
ON SCDD.DocType = 'Job' AND DD.DocID = SCDD.DocID AND DD.LineID = SCDD.LineID AND DD.StockID = SCDD.StockID AND isnull(DD.SerialNumber ,'') = isnull(SCDD.SerialNumber ,'')
WHERE DD.DocID = @DocID
AND STK.IsTangible = 1
AND isnull(STK.RequiresScanning,0) = 1
AND DD.Qty <> 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
AND rtrim(isnull(DD.SerialNumber ,'')) <> ''
AND SCDD.StockControlID is null


--Check for stock still requiring serial numbers
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following item still requires a serial number to be captured: ' + isnull(DD.StockDescription ,'')
FROM Job_Stock DD
LEFT JOIN Projects DM ON DD.DocID =DM.ProjectID
LEFT JOIN AccStock STK ON DD.StockID = STK.StockID
LEFT JOIN (SELECT StockID, DocID, DocType, abs(sum(qty * ratio)) as [Scanned] FROM AccStockControl WHERE DocID = @DocID GROUP BY StockID, DocID, DocType ) SC
ON DD.StockID = SC.StockID AND Sc.DocType = 'Job' AND DD.DocID = SC.DocID
Where DD.docID = @DocID
AND isnull(Stk.RequiresScanning,0) = 1
Group by SC.Scanned, DD.StockDescription
HAVING sum(DD.Qty) > isnull(Scanned,0) ),'')

--Check for stock still requiring batch numbers
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following item still requires a batch number to be captured: ' + CD.StockDescription
FROM Job_Stock CD
LEFT JOIN AccStock STK
ON CD.StockID = STK.StockID  
WHERE DocID = @DocID
AND isnull(STK.RequiresBatchNo,0) = 1
AND isnull(CD.StockBatchID,0) = 0  
GROUP BY CD.StockDescription ),'')

--Check for stock availability
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT Top 1 'The following item does not have enough stock available: ' + DD.StockDescription FROM Job_Stock DD
LEFT JOIN ( SELECT Sum(Qty * Ratio) as [inContainer],StockID, ContainerID, isnull(StockBatchID,0) as [StockBatchID],isnull(SerialNumber,0) as [SerialNumber]
FROM AccStockControl
WHERE  (DocType <> 'Job' AND DocID <> @DocID )
Group By  StockID, ContainerID, isnull(StockBatchID,0),isnull(SerialNumber,0) ) SC
ON DD.StockID = SC.StockID AND DD.ContainerID = SC.ContainerID AND isnull(DD.StockBatchid,0) = isnull(SC.StockBatchID,0)
LEFT JOIN (SELECT StockID, IsTangible, RequiresScanning FROM AccStock) STK
ON DD.StockID = STK.StockID
WHERE  DD.DocID = @DocID
AND isnull(DD.Qty,0) > isnull(SC.InContainer,0)
AND isnull(STK.RequiresScanning,0) = 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
AND STK.IsTangible =1),'')

--Check if valid accounting period
SET @ValidPeriod = (SELECT Count(AccPeriodID) FROM accaccountingperiod  WHERE isnull(isClosed, 0) = 0 AND @DateCompleted between StartDate and EndDate)
IF isnull(@ValidPeriod,0) <1  
BEGIN
SET @Error = isnull(@Error,'') + char(13) + 'The document you are attempting to complete has a document date outside of the current period.'
END


IF replace(isnull(@Error,''),char(13),'') = ''
BEGIN
--If there were no validation errors, then do the stock adjustments
DELETE FROM AccStockControl where DocID = @DocID AND isnull(SerialNumber,'') = '' AND DocType = 'Job'

INSERT INTO AccStockControl ( StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy,Ratio, UnitSellingPriceEx, UnitPurchasePriceEx, DivisionID, ContainerID, ReportCategoryID, ProjectID, StockBatchID)
SELECT DD.StockID, DD.DocID, 'Job', DD.LineID, @DateCompleted,  
(-1) * DD.QTY / STK.SoldByToPurchasedByRatio, STK.PurchasedBy, STK.SoldBy, STK.SoldByToPurchasedByRatio,
DD.PriceEx * STK.SoldByToPurchasedByRatio,
DD.CostPriceEx * STK.SoldByToPurchasedByRatio,
DM.DivID,  DD.ContainerID, DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID), DD.StockBatchID
FROM Job_Stock DD
LEFT JOIN Projects DM
ON DD.DocID = DM.ProjectID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning FROM AccStock) STK
ON DD.StockID = STK.StockID
WHERE DD.DocID = @DocID
AND STK.IsTangible = 1
AND isnull(STK.RequiresScanning,0) = 0
AND DD.Qty <> 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
END
END

UPDATE Projects 
SET IsComplete = 1 ,
DateCompleted = @DateCompleted
where ProjectID = @DocID


IF ISNULL(@Error,'') = ''
BEGIN
SELECT 1 as [Result],
'Success' as [Error]
END

--If there were validation errors, then return them as text
ELSE
BEGIN
SELECT  0,@Error AS [Error] WHERE replace(isnull(@Error,''),char(13),'') <> ''
END
GO