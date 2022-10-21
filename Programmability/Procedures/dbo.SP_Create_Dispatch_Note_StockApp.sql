SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Create_Dispatch_Note_StockApp] 
(
 @UserID  Bigint,
 @FromDocID  Bigint,
 @StockID  bigint,
 @QtyToDispatch bigint,
 @SerialNumber  Varchar(255),
 @BatchNumber  varchar(255),
 @ContainerID  bigint,
 @RefNo  varchar(255)
)

AS

--Created by : Hal Fynn
--Created date : 2018/10/24 14:29
--Last modified by : Charl Wessels - van As
--Last modified : 2022/09/31 14:00

/*
DECLARE @UserID as Bigint =1
DECLARE @FromDocID as Bigint = 1-918
DECLARE @StockID as bigint = 5
DECLARE @QtyToDispatch as float =6.5
DECLARE @SerialNumber as Varchar(255) = null
DECLARE @BatchNumber as varchar(255) = null
DECLARE @ContainerID as bigint = 1
DECLARE @RefNo as varchar(255) = 'Testing'
*/

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

--Local Variable
DECLARE @DispatchDocID as bigint
DECLARE @BatchID as bigint
DECLARE @CreatedIDs as TABLE ([Id] Bigint)

--Find a matching batch ID
IF isnull(@BatchNumber,'') <> '' 
BEGIN
	SET @BatchID = (SELECT Top 1 StockBatchID FROM AccStockBatch WHERE StockID = @StockID AND Batchnumber like @BatchNumber )
END

--Charl removed---
--Find any open dispatch notes linked to the sales order / invoice
--SET @DispatchDocID = (SELECT Top 1 DocID FROM DEBTOR_MASTER where DocType = 'Dispatch Note' AND PreviousDocID is not null AND PreviousDocID = @FromDocID AND DocStatus <> 'Completed')

--Charl Set @Refno to populate the Other4 field---
--No open dispatch note found, so create a new one. 
IF isnull(@DispatchDocID,0) = 0  AND @QtyToDispatch <> 0
BEGIN
	INSERT INTO  DEBTOR_MASTER ( CreatedBy, DateCreated,DateCompleted, EntityID, DocType, DocStatus, Memo, PreviousDocID, SalesRepID, ClientPO, LastUpdated,ProjectID,ETA, DivisionID, Delivery, Courier, Address, City, Region, Country, Code, Currency, ROE, TaxTypeID, Tax, DocNo, AttentionOf, CareOFID, DeliveryAddressID, Descr,Other1, Other2, Other3,Other4,Other5, Other6, Waybill)
	OUTPUT inserted.DocID INTO @CreatedIDs
	SELECT Top 1  @UserID, getdate(),getdate(), EntityID, 'Dispatch Note' as [DocType], 'Open' as  DocStatus, Memo, @FromDocID as [PreviousDocID], SalesRepID, ClientPO,  getdate() as [LastUpdated],ProjectID,ETA, DivisionID, Delivery, Courier, Address, City, Region, Country, Code, Currency, ROE, TaxTypeID, Tax, null as [DocNo], AttentionOf, CareOFID, DeliveryAddressID, Descr,Other1, Other2, Other3,@refno,Other5, Other6, Waybill
	FROM DEBTOR_MASTER WHERE DocID = @FromDocID

	SET @DispatchDocID = (SELECT Top 1 ID FROM @CreatedIDs)
	EXEC SP_SetDocNo @DispatchDocID, 'Dispatch Note'
END

--Add line item to the existing/created dispatch note if it doesn't already exist.
INSERT INTO DEBTOR_DETAIL (DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID , GroupName, Rank,
SupplierID, ProjectID, DivisionID, ReportCategoryID, SerialNumber, UseLandedCost , ETADate, AssetID, StockBatchID, HandlingFeePerc, JobDepartmentID, bufferPerc, BufferPrice, WaybillNum)

SELECT Top 1 
@DispatchDocID , DD.StockID, DD.StockCode, DD.StockDescription, 0 as [Qty], PriceCategoryID, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, DD.ContainerID , GroupName, Rank,
SupplierID, ProjectID, DivisionID, ReportCategoryID, CASE WHEN STK.RequiresScanning = 1 THEN @SerialNumber ELSE null END as [SerialNumber], UseLandedCost , ETADate, AssetID, CASE WHEN STK.RequiresBatchNo  = 1 THEN  @BatchID ELSE null END as [StockBatchID], HandlingFeePerc, JobDepartmentID, bufferPerc, BufferPrice, WaybillNum
FROM DEBTOR_DETAIL DD
LEFT JOIN ( SELECT DD.LineID, DD.StockID, DD.ContainerID 
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT StockID, RequiresScanning, RequiresBatchNo  FROM AccStock ) STK
	ON DD.StockID = STK.StockID 
	WHERE DD.DocID = @DispatchDocID 
	AND DD.StockID = @StockID 
	AND DD.ContainerID = @ContainerID 
	AND CASE WHEN STK.RequiresScanning = 1 THEN @SerialNumber ELSE '' END  = isnull(@SerialNumber,'') 
	AND isnull(StockBatchID,0) = isnull(@BatchID,0) ) DDM
ON DD.StockID = DDM.StockID  AND DD.ContainerID = DDM.ContainerID 
LEFT JOIN (SELECT StockID, RequiresScanning, RequiresBatchNo, IsTangible   FROM AccStock ) STK
ON DD.StockID = STK.StockID 
WHERE DD.DocID = @FromDocID 
AND DD.StockID  = @StockID
AND DD.ContainerID = @ContainerID 
AND DDM.LineID is null
AND STK.IsTangible = 1
AND @QtyToDispatch <> 0

--Now update the line item with the scanned stock item's details 
UPDATE DEBTOR_DETAIL
SET Qty = CASE WHEN STK.RequiresScanning = 1 THEN 1 ELSE isnull(DD.Qty,0) + isnull(@QtyToDispatch ,0) END
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT StockID, RequiresScanning, RequiresBatchNo  FROM AccStock ) STK
ON DD.StockID = STK.StockID 
WHERE DD.DocID = @DispatchDocID 
AND DD.StockID  = @StockID
AND DD.ContainerID = @ContainerID 
AND isnull(DD.StockBatchID,0) = isnull(@BatchID ,0)
AND isnull(DD.SerialNumber,'' ) Like isnull(@SerialNumber,'')
AND @QtyToDispatch <> 0

--Also update the Picking tables
UPDATE PICKING_SLIP_DETAIL
SET DatePicked = getdate(),
QtyPicked = isnull(PSD.QtyPicked,0) + isnull(@QtyToDispatch,0)
FROM PICKING_SLIP_DETAIL PSD
LEFT JOIN ( SELECT max(DD.LineID) as [LineID],  DD.StockID, DD.ContainerID 
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT StockID, RequiresScanning, RequiresBatchNo  FROM AccStock ) STK
	ON DD.StockID = STK.StockID 
	WHERE DD.DocID = @FromDocID 
	AND DD.StockID = @StockID 
	AND DD.ContainerID = @ContainerID 
	GROUP BY DD.StockID, DD.ContainerID) DD
ON PSD.OriginLineID = DD.LineID 
LEFT JOIN(SELECT Max(docID) AS [PSMDocID], OriginDocID FROM  PICKING_SLIP_DETAIL WHERE PickedBy = @UserID GROUP BY OriginDocID) PSM
ON PSD.OriginDocID = PSM.OriginDocID AND PSD.DocID = PSM.PSMDocID 
WHERE PSD.OriginDocID  = @FromDocID 
AND PSD.OriginDocType = 'Sales Order'
AND PSD.OriginLineID = DD.LineID
AND PSD.PickedBy = @UserID 
AND PSM.PSMDocID is not null


IF isnull(@SerialNumber,'') <> '' 
BEGIN
Insert Into AccStockSerialNoStore (StockID,DocID,SerialNum)
Values (
@StockID,
@DispatchDocID,
@SerialNumber)
END

--Return the Dispatch Note's DocID
SELECT @DispatchDocID as [DocID]


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO