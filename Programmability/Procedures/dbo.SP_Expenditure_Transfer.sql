SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Expenditure_Transfer] (@DocID INT , @Action VARCHAR(50), @UserID INT)
AS

/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2019/02/06
Last modified by  :     Dylan Auton
Last modified     :     2019/02/07

***************************************************************************/

--DECLARE @DocID INT
--DECLARE @Action VARCHAR(50)
--DECLARE @UserID INT

--SET @DocID = 890
--SET @Action = 'Complete'
----SET @Action = 'Complete'
--SET @UserID = 1

DECLARE @Error as varchar(8000)


--status checks
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
      SELECT 
            CASE WHEN (@Action = 'Transfer' AND EM.DocStatus <> 'Open') /*OR (@Action = 'Complete' AND EM.DocStatus <> 'In Transit')*/ THEN 'Cannot ' + @Action + ' an item currently in ' + EM.DocStatus + ' status.' END
      FROM EXPENDITURE_MASTER EM
      where EM.DocID = @DocID
            AND (@Action = 'Transfer' OR @Action = 'Complete')
),'')

--stock availability
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
      SELECT 
            CASE WHEN Sum(AC.Qty * AC.Ratio) < EM.Qty THEN 'The following items do not have enough stock available: ' + EM.StockCode + ':' + EM.StockDescription + '.' END
      FROM AccStockControl AC
      LEFT JOIN EXPENDITURE_MASTER EM
            ON EM.DocID = @DocID
      where AC.StockID = EM.StockID
            AND AC.ContainerID = EM.FromContainerID
            AND AC.AdjustDate <= EM.DateCompleted
            AND NOT (AC.DocType = 'Stock Transfer' AND AC.DocID = @DocID )
            AND @Action = 'Transfer'
      GROUP BY EM.StockCode, EM.StockDescription,EM.QTY
),'')

--recieving restrictions
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
      SELECT 
            CASE WHEN ProcessedBy <> @UserID THEN 'Only the user that is receiving this stock can complete this transfer.' END
      FROM EXPENDITURE_MASTER CD 
      WHERE DocID = @DocID 
            AND (SELECT ISNULL(Selected,0) FROM CRMSetup WHERE Description = 'AccValid' AND Variable = 'StockTransferRestictReceiving') = 1
            AND @Action = 'Complete'
),'')

--accounting periods
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
      SELECT 
            CASE WHEN Count(AccPeriodID) = 0 THEN 'The document you are attempting to complete has a document date outside of the current period.' END
      FROM accaccountingperiod AP
      LEFT JOIN EXPENDITURE_MASTER EM
            ON EM.DocID = @DocID
      WHERE isnull(AP.isClosed, 0) = 0 
            AND ISNULL(EM.DateCompleted,GetDate()) between AP.StartDate AND AP.EndDate 
            AND AP.DivisionID = Em.DivisionID
            --AND (SELECT ISNULL(Selected,0) FROM CRMSetup WHERE Description = 'AccValid' AND Variable = 'ValidatePeriod') = 1
            AND (@Action = 'Transfer' OR @Action = 'Complete')
),'')

----serial numbers OUT of container
--SET @Error = isnull(@Error,'') + char(13) + ISNULL(
--(
--      SELECT 
--            CASE WHEN sum(DD.Qty) - isnull(Scanned,0) > 0 THEN 'The following item(s) still require serial numbers to be captured: ' + DD.StockDescription + '.' END
--      FROM EXPENDITURE_MASTER DD
--      LEFT JOIN AccStock STK 
--            ON DD.StockID = STK.StockID
--      LEFT JOIN (SELECT StockID, DocID, DocType, abs(sum(qty * ratio)) as [Scanned] FROM AccStockControl WHERE DocID = @DocID AND  Qty < 0 GROUP BY StockID, DocID, DocType ) SC
--            ON DD.StockID = SC.StockID 
--                  AND DD.DocType = Sc.DocType 
--                  AND DD.DocID = SC.DocID 
--      Where DD.docID = @DocID
--            AND isnull(Stk.RequiresScanning,0) = 1
--            AND (@Action = 'Transfer' OR @Action = 'Complete')
--      Group by SC.Scanned, DD.StockDescription
--),'')

--Batch numbers
SET @Error = isnull(@Error,'') + char(13) + ISNULL(
(
      SELECT 
            CASE WHEN count(CD.StockID) > 0 THEN 'The following items still require batch numbers to be captured: ' + CD.StockDescription + '.' END
      FROM EXPENDITURE_MASTER CD 
      LEFT JOIN AccStock STK 
            ON CD.StockID = STK.StockID  
      WHERE DocID = @DocID 
            AND isnull(STK.RequiresBatchNo,0) = 1 
            AND isnull(CD.StockBatchID,0) = 0 
            AND @Action = 'Complete'
      GROUP BY CD.StockDescription 
),'')

----Serial numbers INTO container
--SET @Error = isnull(@Error,'') + char(13) + ISNULL(
--(
--      SELECT 
--            CASE WHEN COUNT(SC.SerialNumber) > 0 THEN 'There are ' + CONVERT(VARCHAR,COUNT(SC.SerialNumber)) + ' item(s) that still require serial numbers to be verified.' END
--      FROM EXPENDITURE_MASTER EM 
--      LEFT JOIN AccStockControl SC 
--            ON SC.DocID = EM.DocID 
--      WHERE EM.DocID = @DocID
--            AND SC.DocType = 'Stock Transfer' 
--            AND SC.DocID = EM.DocID
--            AND SC.StockID = EM.StockID
--            AND SC.ContainerID = EM.ToContainerID
--            AND ISNULL(SC.IsVerified,0) = 0 
--            AND @Action = 'Complete'
--            AND (EM.CreatedBy <> EM.ProcessedBy AND EM.CreatedBy <> @USerID)
--),'')



IF replace(isnull(@Error,''),char(13),'') = ''
BEGIN

--Transfer
      UPDATE EXPENDITURE_MASTER
      SET DocStatus = 'In Transit'
      WHERE DocID = @DocID 
            AND @Action = 'Transfer'

--Complete

      UPDATE EXPENDITURE_MASTER
      SET DocStatus = 'Completed'
      WHERE DocID = @DocID 
            AND @Action = 'Complete'

      DELETE FROM AccStockControl 
      where doctype = 'Stock Transfer' 
            AND DocID = @DocID
            AND isnull(SerialNumber,'') =''
            AND @Action = 'Complete'
      
      DELETE FROM AccStockControlValuation 
      where doctype = 'Stock Transfer' 
            AND DocID = @DocID      
            AND @Action = 'Complete'
      
      --OUT
      INSERT INTO AccStockControl(StockID,DocID,DocType,AdjustDate,QTY,PurchasedBy,SoldBy,Ratio,UnitPurchasePriceEx,UnitSellingPriceEx,DivisionID,ReportCategoryID,
                                                ContainerID,LineID,StockBatchID,ShippingContainerID,PageNum,LineNum, SerialNumber, ProjectID)
      SELECT
            EM.StockID,
            EM.DocID,
            'Stock Transfer',
            EM.DateCompleted,
            -1 * EM.QTY / S.SoldByToPurchasedByRatio,
            S.PurchasedBy,
            S.SoldBy,
            S.SoldByToPurchasedByRatio,
            0,
            EM.CostPriceEx * EM.ROE * S.SoldByToPurchasedByRatio,
            EM.DivisionID,
            EM.ReportCategoryID,
            EM.FromContainerID,
            EM.DOcID,
            EM.StockbatchID,
            EM.ShippingDocID,
            EM.PageNum,
            EM.LineNum,
			EM.SerialNumber,
			EM.ProjectID
      FROM EXPENDITURE_MASTER EM
      LEFT JOIN AccStock S
            ON S.StockID = EM.StockID
      WHERE EM.DocID = @DocID
            --AND isnull(S.RequiresScanning,0) = 0 
            AND @Action = 'Complete'
      
      --IN
      INSERT INTO AccStockControl(StockID,DocID,DocType,AdjustDate,QTY,PurchasedBy,SoldBy,Ratio,UnitPurchasePriceEx,UnitSellingPriceEx,DivisionID,ReportCategoryID,
                                                ContainerID,LineID,StockBatchID,ShippingContainerID,PageNum,LineNum, SerialNumber, ProjectID)
      SELECT
            CASE WHEN ISNULL(EM.MigratedStockID,0) = 0  THEN EM.StockID ELSE MigratedStockID END,
            EM.DocID,
            'Stock Transfer',
            DATEADD(SECOND, 1,EM.DateCompleted),
            1 * EM.QTY / S.SoldByToPurchasedByRatio,
            S.PurchasedBy,
            S.SoldBy,
            S.SoldByToPurchasedByRatio,
            EM.CostPriceEx * EM.ROE * S.SoldByToPurchasedByRatio,
            0,
            EM.DivisionID,
            EM.ReportCategoryID,
            EM.ToContainerID,
            EM.DOcID,
            EM.StockbatchID,
            EM.ShippingDocID,
            EM.PageNum,
            EM.LineNum,
			EM.SerialNumber,
			EM.ProjectID
      FROM EXPENDITURE_MASTER EM
      LEFT JOIN AccStock S
            ON S.StockID = EM.StockID
      WHERE EM.DocID = @DocID
            --AND isnull(S.RequiresScanning,0) = 0 
            AND @Action = 'Complete'
      
END

--ELSE

--BEGIN

      SELECT @Error

--END
GO