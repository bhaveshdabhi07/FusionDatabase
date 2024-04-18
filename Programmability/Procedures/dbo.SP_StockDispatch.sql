SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_StockDispatch]
(@DocID bigint)
AS

--Created by: Hal Fynn
--Created date: 2016/02/05 09:39
--Last modified by: Jarod Hardouin
--Last modified: 2023/01/18 13:25
--Comments: Added a check for: 'Check if dispatch notice has already been completed'


SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--DECLARE @DocID int = 42952
DECLARE @Error as varchar(8000)
DECLARE @ValidPeriod as Integer
DECLARE @AutoCreateInvoice as bit

SET @AutoCreateInvoice = (SELECT Top 1 Selected FROM CRMSetup where [Description] = 'AccValid' AND [Variable] ='DispatchNoteCreate')


--Check for any serial numbers scanned directly to the DEBTOR_DETAIL table and add them to AccStockControl if they don't already exist
INSERT INTO AccStockControl ( StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy,Ratio, UnitSellingPriceEx, UnitPurchasePriceEx, DivisionID, ContainerID, ReportCategoryID, ProjectID, StockBatchID,SerialNumber )
SELECT DD.StockID, DD.DocID, DM.DocType, DD.LineID, DM.DateCompleted,  
(-1) * DD.QTY / STK.SoldByToPurchasedByRatio, STK.PurchasedBy, STK.SoldBy, STK.SoldByToPurchasedByRatio,
DD.PriceEx * STK.SoldByToPurchasedByRatio,
DD.CostPriceEx * STK.SoldByToPurchasedByRatio,
DM.DivisionID,  DD.ContainerID, DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID), DD.StockBatchID,
DD.SerialNumber
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN AccStockControl SCDD
ON DM.DocType = SCDD.DocType AND DD.DocID = SCDD.DocID AND DD.LineID = SCDD.LineID AND DD.StockID = SCDD.StockID AND isnull(DD.SerialNumber ,'') = isnull(SCDD.SerialNumber ,'')
WHERE DD.DocID = @DocID
AND STK.IsTangible = 1
AND isnull(STK.RequiresScanning,0) = 1
AND DD.Qty <> 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
AND rtrim(isnull(DD.SerialNumber ,'')) <> ''
AND SCDD.StockControlID is null



--Check if this will over-dispatch stock based on the previous sales order / invoice
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT Top 1  'This Dispatch Note can not be completed because you are attempting to over-dispatch the following item: ' +  DD.StockCode
FROM DEBTOR_MASTER DM  
LEFT JOIN (SELECT StockId, Qty,DocID, StockCode FROM DEBTOR_DETAIL) DD  
ON DM.DocID = DD.DocID  
LEFT JOIN ( SELECT DocID, StockID, Sum(isnull(DDc.Qty,0) *isnull(DDm.Qty,1)) as [Invoiced]
FROM DEBTOR_DETAIL DDc
LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL)  DDm
ON isnull(DDc.ComponentOfLineID,0) = DDm.LineID
Group By StockID, DocID) DDI  
ON DM.PreviousDocID = DDI.DocID AND DD.StockID = DDI.StockID  
where PreviousDocID = (SELECT Top 1 PreviousDocID FROM DEBTOR_MASTER WHERE DocID = @DocID) AND DM.DocType = 'Dispatch Note'
GROUP BY DD.StockID, Invoiced, DD.StockCode  
Having Invoiced < Sum(IsNull(DD.Qty, 0)) ),'')

--Check if dispatch notice has already been completed
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT Top 1  'This dispatch note has already been completed.'
FROM DEBTOR_MASTER DM  
where DocStatus = 'Completed' and DocID = @DocID), '')

--Check for stock still requiring serial numbers
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following item still requires a serial number to be captured: ' + isnull(DD.StockDescription ,'')
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM ON DD.DocID =DM.DocID
LEFT JOIN AccStock STK ON DD.StockID = STK.StockID
LEFT JOIN (SELECT StockID, DocID, DocType, abs(sum(qty * ratio)) as [Scanned] FROM AccStockControl WHERE DocID = @DocID GROUP BY StockID, DocID, DocType ) SC
ON DD.StockID = SC.StockID AND DM.DocType = Sc.DocType AND DD.DocID = SC.DocID
Where DD.docID = @DocID
AND isnull(Stk.RequiresScanning,0) = 1
Group by SC.Scanned, DD.StockDescription
HAVING sum(DD.Qty) > isnull(Scanned,0) ),'')

--Check for stock still requiring batch numbers
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT top 1 'The following item still requires a batch number to be captured: ' + CD.StockDescription
FROM DEBTOR_DETAIL CD
LEFT JOIN AccStock STK
ON CD.StockID = STK.StockID  
WHERE DocID = @DocID
AND isnull(STK.RequiresBatchNo,0) = 1
AND isnull(CD.StockBatchID,0) = 0  
GROUP BY CD.StockDescription ),'')

--Check for stock availability
SET @Error = isnull(@Error,'') + char(13) +
isnull((SELECT Top 1 'The following item does not have enough stock available: ' + DD.StockDescription FROM DEBTOR_DETAIL DD
LEFT JOIN ( SELECT Sum(Qty * Ratio) as [inContainer],StockID, ContainerID, isnull(StockBatchID,0) as [StockBatchID],isnull(SerialNumber,0) as [SerialNumber]
FROM AccStockControl
WHERE  (DocType <> 'Dispatch Note' AND DocID <> @DocID )
Group By  StockID, ContainerID, isnull(StockBatchID,0),isnull(SerialNumber,0) ) SC
ON DD.StockID = SC.StockID AND DD.ContainerID = SC.ContainerID AND isnull(DD.StockBatchid,0) = isnull(SC.StockBatchID,0)
LEFT JOIN (SELECT StockID, IsTangible, RequiresScanning FROM AccStock) STK
ON DD.StockID = STK.StockID
WHERE  DD.DocID = @DocID
AND isnull(DD.Qty,0) > isnull(SC.InContainer,0)
AND isnull(STK.RequiresScanning,0) = 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
AND STK.IsTangible =1),'')

SET @Error = isnull(@error,'') + char(13) + ISNULL(
(Select 
--*
Top 1 'The following item does not have enough stock available in the batch selected: ' + DD.StockDescription  + '- Batch No: ' + sb.BatchNumber
from Debtor_Detail DD
Left Join (Select SUM(QTY * Ratio) as [InContainer], StockID, ContainerID, ISNULL(StockBatchID,0) as [StockBatchID], ISNULL(SerialNumber,0) as [SerialNumber]
From AccStockControl
Where (DocType <> 'Distpach Note' ANd DocID <> @DocID)
Group By StockID, ContainerID, ISNULL(StockBatchID,0), ISNULL(SerialNumber,0) ) SC
ON DD.StockID = SC.StockID AND DD.ContainerID = SC.ContainerID AND ISNULL(DD.StockBatchID,0) = ISNULL(SC.StockBatchID,0)
Left Join (Select StockID, IsTangible, RequiresScanning, RequiresBatchNo From AccStock) STK
ON DD.StockID = STK.StockID
Left Join AccStockBatch SB
ON DD.StockBatchID = SB.StockBatchID
Where DD.DocID = @DocID
AND ISNULL(DD.QTY,0) > ISNULL(SC.InContainer,0)
AND ISNULL(STK.RequiresScanning,0) = 0
AND ISNULL(Dd.ComponentOfLineID,0) = 0
AND STK.IsTangible = 1 AND STK.RequiresBatchNo = 1)
, '')

--Check if valid accounting period
SET @ValidPeriod = (SELECT Count(AccPeriodID) FROM accaccountingperiod  WHERE isnull(isClosed, 0) = 0 AND (SELECT Top 1 DateCompleted FROM DEBTOR_MASTER WHERE DocID = @DocID) between StartDate and EndDate)
IF isnull(@ValidPeriod,0) <1  
BEGIN
SET @Error = isnull(@Error,'') + char(13) + 'The document you are attempting to complete has a document date outside of the current period.'
END


IF replace(isnull(@Error,''),char(13),'') = ''
	BEGIN
	--If there were no validation errors, then do the stock adjustments
		DELETE FROM AccStockControl where doctype = (SELECT Top 1 DocType FROM DEBTOR_MASTER where DocID = @DocID) and DocID = @DocID AND isnull(SerialNumber,'') = ''

		INSERT INTO AccStockControl ( StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy,Ratio, UnitSellingPriceEx, UnitPurchasePriceEx, DivisionID, ContainerID, ReportCategoryID, ProjectID, StockBatchID)
		SELECT DD.StockID, DD.DocID, DM.DocType, DD.LineID, DM.DateCompleted,  
		(-1) * DD.QTY / STK.SoldByToPurchasedByRatio, STK.PurchasedBy, STK.SoldBy, STK.SoldByToPurchasedByRatio,
		DD.PriceEx * STK.SoldByToPurchasedByRatio,
		DD.CostPriceEx * STK.SoldByToPurchasedByRatio,
		DM.DivisionID,  DD.ContainerID, DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID), DD.StockBatchID
		FROM DEBTOR_DETAIL DD
		LEFT JOIN DEBTOR_MASTER DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning FROM AccStock) STK
		ON DD.StockID = STK.StockID
		WHERE DD.DocID = @DocID
		AND STK.IsTangible = 1
		AND isnull(STK.RequiresScanning,0) = 0
		AND DD.Qty <> 0
		AND ISNULL(DD.ComponentOfLineID,0) = 0

		UPDATE PICKING_SLIP_DETAIL
		SET DateChecked = getdate()
		WHERE DateChecked is null
		AND OriginDocType = 'Sales Order'
		AND originDocID = @DocID

		UPDATE DEBTOR_MASTER SET DocStatus = 'Completed' where docid = @DocID


		IF @AutoCreateInvoice = 1
			BEGIN
				EXEC SP_Create_Doc_From  @DocID , 'Dispatch Note', 'Invoice', 0, 0, 1,'Completed',0
			END
		ELSE
			BEGIN
				SELECT Convert(bigint,1) as [Result],
				'' as [Error]
			END
	END
--If there were validation errors, then return them as text
ELSE
	BEGIN
		SELECT  0,@Error AS [Error] WHERE replace(isnull(@Error,''),char(13),'') <> ''
	END




SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO