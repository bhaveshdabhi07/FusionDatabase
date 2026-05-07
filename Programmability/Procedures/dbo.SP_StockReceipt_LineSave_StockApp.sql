SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_StockReceipt_LineSave_StockApp]
(
@LineID bigint,
@Qty float,
@GRNDocID bigint,
@BatchNumber varchar(255),
@SerialNumber varchar(255),
@ContainerID int,
@SplitQty float,
@SplitLength float,
@SplitWidth float,
@SplitHeight float,
@RefNo varchar(255)
)
AS


--Created by			: Johan Beukes
--Created date			: 2025/10/17 16:47
--Last modified			: Johan Beukes
--Last modified Date	: 2026/04/23 14:45
--Last modified Comment : Changed SP to update existing stock in GRN rather than create a new record every time as it was causing ERP Total calculations to show incorrectly for Serialised items

/*
DECLARE @LineID as  bigint
DECLARE @Qty as float
DECLARE @GRNDocID as  bigint
DECLARE @BatchNumber as varchar(255)
DECLARE @SerialNumber as varchar(255)
DECLARE @ContainerID as int
DECLARE @SplitQty as float
DECLARE @SplitLength as float
DECLARE @SplitWidth as float
DECLARE @SplitHeight as float
DECLARE @RefNo as varchar(255)
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @Error as varchar(8000)
DECLARE @BatchID as bigint
DECLARE @ExistingLineID as bigint  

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
	--Check for batch number
	IF isnull(@BatchNumber,'') <> ''
	BEGIN
		SET @BatchID = (SELECT Top 1 StockBatchID FROM AccStockBatch where BatchNumber like ltrim(rtrim(@BatchNumber)) AND StockID = (SELECT Top  1 StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID ))
		IF isnull(@BatchID ,0) = 0
		BEGIN
			--Create a new batch number
			INSERT INTO AccStockBatch
			(
				StockID, 
				Batchnumber, 
				ManufacturedDate,
				BestBeforeDate, 
				ExpiryDate,
				DateCreated, 
				CreatedBy 
			)
			SELECT Top 1 
				StockID, 
				LTRIM(rtrim(@BatchNumber )) ,
				GETDATE(), 
				GETDATE(), 
				GETDATE(), 
				GETDATE(), 
				null 
			FROM CREDITOR_DETAIL 
			where LineID = @LineID
			
			SET @BatchID = (SELECT Top 1 StockBatchID FROM AccStockBatch where BatchNumber like ltrim(rtrim(@BatchNumber)) AND StockID = (SELECT Top  1 StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID ))
		END
	END

	BEGIN    
		SET @ExistingLineID = (SELECT Top 1 LineID FROM CREDITOR_DETAIL where DocID = @GRNDocID AND Rank = (SELECT Rank FROM CREDITOR_DETAIL WHERE LineID = @LineID) AND StockID = (SELECT StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID))        
		IF isnull(@ExistingLineID ,0) = 0     
		BEGIN      
			--Add the new line to the document:      
			INSERT INTO CREDITOR_DETAIL 
			(
				DocID,
				StockID, 
				StockCode, 
				StockDescription, 
				Qty, 
				PriceCategoryID,
				PriceEx,
				Discperc,
				TaxTypeID,
				Tax,
				Comments,
				ContainerID,
				GroupName,
				Rank,
				ClientID,
				ProjectID,
				DivisionID,
				ReportCategoryID,
				AssetID,
				StockBatchID,
				HandlingFeePerc,
				JobDepartmentID,
				WaybillNum,
				UseLandedCost,
				SplitQty,
				SplitLength,
				SplitWidth,
				SplitHeight,
				ShippingDocID 
			)      
			SELECT 
				@GRNDocID, 
				StockID, 
				StockCode, 
				StockDescription, 
				@Qty, 
				PriceCategoryID, 
				PriceEx, 
				Discperc,      
				TaxTypeID,
				Tax, 
				Comments, 
				@ContainerID, 
				GroupName, 
				Rank, 
				ClientID, 
				ProjectID, 
				DivisionID, 
				ReportCategoryID,      
				AssetID, 
				CASE WHEN isnull(@BatchID,0) <> 0 THEN @BatchID ELSE Null END, 
				HandlingFeePerc, 
				JobDepartmentID, 
				WaybillNum, 
				UseLandedCost,      
				Case when @SplitQty <> 0 then @SplitQty ELSE null END,      
				Case when @SplitLength <> 0 then @SplitLength ELSE null END,      
				Case when @SplitWidth  <> 0 then @SplitWidth ELSE null END,      
				Case when @SplitHeight<> 0 then @SplitHeight ELSE null END,      
				ShippingDocID      
			FROM CREDITOR_DETAIL      
			WHERE LineID = @LineID        
			
			SET @ExistingLineID = (SELECT Top 1 LineID FROM CREDITOR_DETAIL where DocID = @GRNDocID AND Rank = (SELECT Rank FROM CREDITOR_DETAIL WHERE LineID = @LineID) AND StockID = (SELECT StockID FROM CREDITOR_DETAIL WHERE LineID = @LineID))     
		END    
	ELSE     
		BEGIN      
		--SELECT @ExistingLineID      
		UPDATE CREDITOR_DETAIL SET Qty = Qty + @Qty WHERE LineID = @ExistingLineID     
		END   
	END

	--Finally, do the stock adjustments
	INSERT INTO AccStockControl 
	( 
		StockID, 
		DocID, 
		DocType, 
		LineID, 
		AdjustDate, 
		Qty, 
		PurchasedBy, 
		SoldBy,
		Ratio, 
		UnitSellingPriceEx, 
		UnitPurchasePriceEx, 
		DivisionID, 
		ContainerID, 
		ReportCategoryID, 
		ProjectID, 
		StockBatchID,
		SerialNumber,
		ShippingContainerID, 
		PageNum,
		LineNum
	)
	SELECT 
		DD.StockID, 
		DD.DocID, 
		DM.DocType, 
		DD.LineID, 
		DM.DateCompleted,  
		@Qty, 
		STK.PurchasedBy, 
		STK.SoldBy, 
		STK.SoldByToPurchasedByRatio,
		null as [SellingPrice],
		DD.PriceEx ,
		DM.DivisionID,  
		DD.ContainerID, 
		DD.ReportCategoryID, 
		isnull(DD.ProjectID, 
		DM.ProjectID), 
		DD.StockBatchID,
		CASE WHEN isnull(@SerialNumber,'') <> '' THEN @SerialNumber else null end ,
		DD.ShippingDocID ,
		DD.PageNum,
		DD.LineNum
	FROM CREDITOR_DETAIL DD
	LEFT JOIN CREDITOR_MASTER DM
		ON DD.DocID = DM.DocID
	LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio, SoldBy, PurchasedBy, IsTangible,RequiresScanning FROM AccStock) STK
		ON DD.StockID = STK.StockID
	LEFT JOIN (SELECT StockControlID, DocID, DocType, LineID, SerialNumber FROM AccStockControl ) SC
		ON DD.LineID = SC.LineID 
		AND DD.DocID = SC.DocID 
		AND DM.DocType = SC.DocType
		AND (ISNULL(@SerialNumber,'') = ISNULL(SC.SerialNumber,''))
	WHERE DD.LineID = @ExistingLineID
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
