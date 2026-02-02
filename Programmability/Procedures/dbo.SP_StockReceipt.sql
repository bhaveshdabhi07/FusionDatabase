SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_StockReceipt]
(
@LineID bigint,
@Qty float,
@BatchNumber varchar(255),
@SerialNumber varchar(255),
@ContainerID int,
@SplitQty float,
@SplitLength float,
@SplitWidth float,
@SplitHeight float,
@RefNo varchar(255),
@ExpiryDate datetime = null
)
AS


--Created by : Hal Fynn
--Created date : 2017/09/12 16:47
--Last modified : Hal Fynn
--Last modified Date : 2019/05/22 10:56

/*
DECLARE @LineID as  bigint
DECLARE @Qty as float
DECLARE @BatchNumber as varchar(255)
DECLARE @SerialNumber as varchar(255)
DECLARE @ContainerID as int
DECLARE @SplitQty as float
DECLARE @SplitLength as float
DECLARE @SplitWidth as float
DECLARE @SplitHeight as float
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @Error as varchar(8000)
DECLARE @GRNDocID as bigint
DECLARE @BatchID as bigint
DECLARE @StockID int = (Select StockID From Creditor_Detail Where LineID = @LineID)
DECLARE @RequiresScanning bit = (Select RequiresScanning From AccStock Where StockID = @StockID)

DECLARE @SerialCheck float
Set @SerialCheck = (Select ISNULL(SUM(QTY),0) From AccStockControl Where StockID = @StockID AND SerialNumber = @SerialNumber)

IF (@RequiresScanning = 1 AND @SerialCheck <> 0)
BEGIN
	SET @Error = 'This serial number for this item is already in Stock, please scan a unique Serial number'
END



--Check for stock still requiring serial numbers
IF (SELECT Top 1 RequiresScanning FROM AccStock where StockID = (SELECT Top 1 StockID FROM CREDITOR_DETAIL where lineID = @LineID ) ) = 1 AND ISNULL(@SerialNumber,'') = ''
BEGIN
SET @Error = 'This item requires a serial number to be captured.'
END

--Check for stock still requiring batch numbers
IF (SELECT Top 1 RequiresBatchNo  FROM AccStock where StockID = (SELECT Top 1 StockID FROM CREDITOR_DETAIL where lineID = @LineID ) ) = 1 AND ISNULL(@BatchNumber,'') = ''
BEGIN
SET @Error = 'This item requires a batch number to be captured.'
END


IF replace(isnull(@Error,''),char(13),'') = ''
BEGIN
--If there were no validation errors, then find an existing GRN or create a new one...
SET @GRNDocID = (SELECT Top 1 DocID FROM CREDITOR_MASTER where DocType = 'Goods Received Note' /*AND convert(varchar,DateCompleted,111)  = CONVERT(Varchar,getdate(),111)*/ AND ISNULL(PreviousDocID,0) = (SELECT Top 1 DocID from CREDITOR_DETAIL where LineID = @LineID ))
IF isnull(@GRNDocID,0) = 0
BEGIN
--Create new GRN if existing one not found
INSERT INTO CREDITOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, PreviousDocID,
SalesRepID,ClientPO, LastUpdated, ProjectID, DivisionID, Currency,ROE, TaxTypeID,Tax,
DocNo, DeliveryDate,LastModifiedby,CEDocID, GRVStatus)
SELECT
CreatedBy, GETDATE(), convert(varchar,GETDATE(),111), EntityID, 'Goods Received Note', 'Completed' as [DocStatus], Memo, (SELECT Top 1 DocID from CREDITOR_DETAIL where LineID = @LineID ),
SalesRepID,@RefNo, Getdate(), ProjectID, DivisionID, Currency,ROE, TaxTypeID,Tax,
null as [DocNo], DeliveryDate,LastModifiedby,CEDocID, (Select Top 1 LookupId From Lookup where Class = 'GRVStatus')
FROM CREDITOR_MASTER 
WHERE DocID = (SELECT Top 1 DocID FROM CREDITOR_DETAIL where LineID = @LineID)

SET @GRNDocID = (SELECT Top 1 DocID FROM CREDITOR_MASTER where DocType = 'Goods Received Note' AND convert(varchar,DateCompleted,111)  = CONVERT(Varchar,getdate(),111) AND ISNULL(PreviousDocID,0) = (SELECT Top 1 DocID from CREDITOR_DETAIL where LineID = @LineID ))

EXEC [SP_SetDocNo] @GRNDocID, 'Goods Received Note'
END

--Check for batch number
IF isnull(@BatchNumber,'') <> ''
BEGIN
SET @BatchID = (SELECT Top 1 StockBatchID FROM AccStockBatch where BatchNumber like ltrim(rtrim(@BatchNumber)) AND StockID = (SELECT Top  1 StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID ))
IF isnull(@BatchID ,0) = 0
BEGIN
--Create a new batch number
INSERT INTO AccStockBatch(StockID, Batchnumber, ManufacturedDate,BestBeforeDate, ExpiryDate,DateCreated, CreatedBy )
SELECT Top 1 StockID, LTRIM(rtrim(@BatchNumber )) ,GETDATE(), GETDATE(), ISNULL(@ExpiryDate,GETDATE()), GETDATE(), null FROM CREDITOR_DETAIL where LineID = @LineID
SET @BatchID = (SELECT Top 1 StockBatchID FROM AccStockBatch where BatchNumber like ltrim(rtrim(@BatchNumber)) AND StockID = (SELECT Top  1 StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID ))
END
END


--Add the new line to the document:
INSERT INTO CREDITOR_DETAIL(DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, PriceEx, Discperc,
TaxTypeID,Tax, Comments, ContainerID, GroupName, Rank, ClientID, ProjectID, DivisionID, ReportCategoryID,
SerialNumber, AssetID, StockBatchID, HandlingFeePerc, JobDepartmentID, WaybillNum, UseLandedCost,
SplitQty, SplitLength, SplitWidth, SplitHeight, ShippingDocID )
SELECT @GRNDocID, StockID, StockCode, StockDescription, @Qty, PriceCategoryID, PriceEx, Discperc,
TaxTypeID,Tax, Comments, @ContainerID , GroupName, Rank, ClientID, ProjectID, DivisionID, ReportCategoryID,
@SerialNumber, AssetID, CASE WHEN isnull(@BatchID,0) <> 0 THEN @BatchID ELSE Null END, HandlingFeePerc, JobDepartmentID, WaybillNum, UseLandedCost,
Case when @SplitQty <> 0 then @SplitQty ELSE null END,
Case when @SplitLength <> 0 then @SplitLength ELSE null END,
Case when @SplitWidth  <> 0 then @SplitWidth ELSE null END,
Case when @SplitHeight<> 0 then @SplitHeight ELSE null END,
ShippingDocID
FROM CREDITOR_DETAIL
WHERE LineID = @LineID

--Finally, do the stock adjustments
INSERT INTO AccStockControl ( StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy,Ratio, UnitSellingPriceEx, UnitPurchasePriceEx, DivisionID, ContainerID, ReportCategoryID, ProjectID, StockBatchID,SerialNumber,ShippingContainerID, PageNum,LineNum)
SELECT DD.StockID, DD.DocID, DM.DocType, DD.LineID, DM.DateCompleted,  
DD.QTY, STK.PurchasedBy, STK.SoldBy, STK.SoldByToPurchasedByRatio,
null as [SellingPrice],
DD.PriceEx ,
DM.DivisionID,  DD.ContainerID, DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID), DD.StockBatchID,
CASE WHEN isnull(DD.SerialNumber,'') <> '' THEN DD.SerialNumber else null end ,
DD.ShippingDocID ,
DD.PageNum,
DD.LineNum
FROM CREDITOR_DETAIL DD
LEFT JOIN CREDITOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning,IsMachine FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT StockControlID, DocID, DocType, LineID FROM AccStockControl ) SC
ON DD.LineID = SC.LineID AND DD.DocID = SC.DocID AND DM.DocType = SC.DocType
WHERE DD.DocID = @GRNDocID
AND STK.IsTangible = 1
AND DD.Qty <> 0
AND SC.StockControlID is null
AND DM.DocStatus = 'Completed'

SELECT '' as Result

END
ELSE

--If there were validation errors, then return them as text
SELECT @Error as Result



SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO