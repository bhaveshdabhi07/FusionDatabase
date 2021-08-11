SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
 


CREATE PROCEDURE [dbo].[SP_Stock_Take_Add] 
(
@DocID bigint,
@StockID  bigint,
@ContainerID  bigint,
@BinID bigint,
@SerialNumber  varchar(1000),
@BatchNumber  Varchar(1000),
@Date  datetime,
@UserID	 bigint,
@QtyObserved  float,
@Length  float,
@Width  float,
@Height  float,
@ConfirmingQty bit
)

AS

--Created by		:	Hal Fynn
--Created date		:	2018/09/05 14:42
--Last modified by	:	Hal Fynn
--Last modified		:	2019/06/12 15:17


/*
--Variables for testing
DECLARE @DocID as bigint
DECLARE @StockID as bigint
DECLARE @ContainerID as bigint
DECLARE @BinID as bigint
DECLARE @SerialNumber as varchar(1000)
DECLARE @BatchNumber as Varchar(1000)
DECLARE @Date as datetime
DECLARE @UserID	as bigint
DECLARE @QtyObserved as float
DECLARE @Length as float
DECLARE @Width as float
DECLARE @Height as float
DECLARE @DoNotAdjustStock as bit = 0
DECLARE @ConfirmingQty as bit = 1

SET @DocID  = 50
SET @StockiD = 21
SET @ContainerID = 1
SET @Date = '2019/06/06'
SET @UserID = 1
SET @QtyObserved = 1
SET @SerialNumber = 'ABCDEFG123'
*/

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @ReturnedID as bigint
DECLARE @Errors as Table
(
Error varchar(8000)
)

--Validations
INSERT INTO @Errors 
SELECT 'The DocID ' + convert(varchar, @DocID ) +  ' does not exist.' WHERE isnull(@DocID,0) not in (SELECT DocID FROM AccStockTakeMaster )
UNION ALL
SELECT 'Physical item with StockID "' + convert(varchar,isnull(@StockID,0)) + '" does not exist or is inactive.' WHERE  isnull(@StockID,0) not in (SELECT StockID FROM AccStock where IsTangible = 1 and isnull(IsHidden,0) = 0 )
UNION ALL
SELECT 'Stock container with ContainerID "' +  convert(varchar,isnull(@ContainerID,0)) + '" does not exist or is inactive.' WHERE  isnull(@ContainerID,0) not in (SELECT LinkLookupID FROM LinkLookup where class like 'StockContainer' and isnull(inactive,0) = 0)
UNION ALL
SELECT 'Physical item with StockID "' + convert(varchar,isnull(@StockID,0)) + '" requires a serial number.' WHERE rtrim(isnull(@SerialNumber,'')) = ''  AND  isnull(@StockID,0) in (SELECT StockID FROM AccStock where IsTangible = 1 and isnull(IsHidden,0) = 0 and RequiresScanning = 1 )
UNION ALL
SELECT 'Physical item with StockID "' + convert(varchar,isnull(@StockID,0)) + '" requires a batch number.' WHERE rtrim(isnull(@BatchNumber ,'')) = ''  AND  isnull(@StockID,0) in (SELECT StockID FROM AccStock where IsTangible = 1 and isnull(IsHidden,0) = 0 and RequiresBatchNo  = 1 )
UNION ALL
SELECT 'Quantity observed cannot be less than zero.' WHERE  isnull(@QtyObserved,0) < 0
UNION ALL
SELECT 'Quantity observed for serialized items can only be zero or one.' WHERE rtrim(isnull(@SerialNumber,'')) <> ''   AND   (isnull(@QtyObserved,0) < 0 OR isnull(@QtyObserved,0) > 1 )
UNION ALL
SELECT 'Length cannot be less than zero.' WHERE  isnull(@Length ,0) < 0
UNION ALL
SELECT 'Width cannot be less than zero.' WHERE  isnull(@Width,0) < 0
UNION ALL
SELECT 'Height cannot be less than zero.' WHERE  isnull(@Height ,0) < 0
UNION ALL
SELECT 'Stock Take Date "' +  convert(varchar,@Date,111) + '" is in a closed financial period.' WHERE  (SELECT top 1 LinkedTo FROM LinkLookup WHERE LinkLookupID = @ContainerID ) IN (SELECT DivisionID FROM AccAccountingPeriod WHERE IsClosed = 1 AND @Date Between StartDate AND EndDate)


--If validation failed, return the reason for failure:
IF (SELECT Count(Error) FROM @Errors) > 0 
BEGIN
	SELECT top 1 1 as [Failed], Error as [FailureReason], 0 as [ReturnedStockTakeID]  FROM @Errors 
END


DECLARE @RowIDs as table
(
AccStockTakeID bigint
)

--If validation passed, process and return the generated ID
IF (SELECT Count(Error) FROM @Errors) = 0  AND @ConfirmingQty = 0
BEGIN
		INSERT INTO  AccStockTake (DocID, StockID, DateCaptured, QtyCaptured,  CapturedBy, ContainerID, BinID, AdjustStock,NewQty, DivisionID, CreatedBy, SerialNumber, [Length], [Width], [Height], StockBatchID)
		OUTPUT  inserted.AccStockTakeID  INTO @RowIDs
		SELECT 
		@DocID, 
		@StockID, 
		@Date, 
		@QtyObserved,
		@UserID, 
		@ContainerID, 
		@BinID,
		1 as [AdjustStock],
		@QtyObserved, 
		LLC.LinkedTo, 
		@UserID, 
		CASE WHEN STK.RequiresScanning = 1 THEN ltrim(rtrim(@SerialNumber )) ELSE null END,
		CASE WHEN Stk.IsSplittable = 1 THEN @Length ELSE null END,
		CASE WHEN Stk.IsSplittable = 1 THEN CASE WHEN STK.SplitType >= 1  THEN @Width  ELSE STK.Width /1000 END END ,
		CASE WHEN Stk.IsSplittable = 1 THEN CASE WHEN STK.SplitType >= 2  THEN @Height   ELSE STK.Height / 1000 END END ,
		CASE WHEN STK.RequiresBatchNo = 1 THEN SB.StockBatchID ELSE null END 
		FROM AccStock STK
		CROSS JOIN (SELECT * FROM Linklookup where linkLookupID = @ContainerID ) LLC
		LEFT JOIN (SELECT top 1  * FROM AccStockBatch WHERE StockID = @StockID AND ltrim(Rtrim(BatchNumber)) Like ltrim(rtrim(@BatchNumber ))) SB
		ON STK.StockID = @StockID
		WHERE STK.StockID = @StockID 
		AND STK.IsTangible = 1
		
		--Finally, return the newly created ID
		SELECT top 1 0 as [Failed], 'Success' as [FailureReason], AccStockTakeID as [ReturnedStockTakeID]  FROM @RowIDs  
END
IF (SELECT Count(Error) FROM @Errors) = 0  AND @ConfirmingQty = 1
BEGIN
		UPDATE  AccStockTake 
		SET QtyConfirmed = @QtyObserved,
		NewQty = @QtyObserved 
		OUTPUT  inserted.AccStockTakeID  INTO @RowIDs
		FROM AccStockTake ST
		LEFT JOIN (SELECT top 1  * FROM AccStockBatch WHERE StockID = @StockID AND ltrim(Rtrim(BatchNumber)) Like ltrim(rtrim(@BatchNumber ))) SB
		ON ST.StockID = @StockID
		WHERE ST.StockID = @StockID 
		AND ST.DocID = @DocID 
		AND ST.ContainerID = @ContainerID 
		AND isnull(ST.BinID,0) = isnull(@BinID,0)
		AND isnull(ST.StockBatchID,0) = isnull(SB.StockBatchID,0)
		AND isnull(ST.SerialNumber,'') like isnull(@SerialNumber,'')
		AND isnull(ST.BinID,0 ) = isnull(@BinID ,0)

		--Finally, return the newly created ID
		SELECT top 1 0 as [Failed], 'Success' as [FailureReason], AccStockTakeID as [ReturnedStockTakeID]  FROM @RowIDs  
END


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO