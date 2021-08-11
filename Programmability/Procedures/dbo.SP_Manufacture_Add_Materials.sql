SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Add_Materials]
(
@StockID  bigint,
@LineID  bigint,
@Qty  float,
@SplitQty  float,
@SplitLengthRatio  float,
@SplitWidthRatio  float,
@SplitHeightRatio  float,
@Ranking  int
)

AS


--Created by : Hal Fynn
--Created date : 2017/10/06 17:02
--Last modified : 2017/10/07 13:40

/*
DECLARE @StockID as bigint
DECLARE @LineID as bigint
DECLARE @Qty as float
DECLARE @SplitQty as float
DECLARE @SplitLengthRatio as float
DECLARE @SplitWidthRatio as float
DECLARE @SplitHeightRatio as float
DECLARE @Ranking as int
SET @StockID = 28
SET @LineID  = 523
SET @Qty = 2
SET @Ranking =1
*/




DECLARE @StkTable as TABLE
(
ID int identity (1,1),
StockID bigint,
StockCode varchar(4000),
StockDescription varchar(4000),
Strength float,
Wastage float,
DepSellingQty float,
DepSplitQty float,
DepSplitLength float,
DepSplitWidth float,
DepSplitHeight float,
SplitType int,
IsSplittable bit
)

DECLARE @ReturnedIDs as Table
(ID bigint)


--Populate a temp table with all components
INSERT INTO @StkTable (StockID, StockCode, StockDescription, Strength, DepSellingQty,DepSplitQty, DepSplitLength, DepSplitWidth, DepSplitHeight, SplitType, IsSplittable, Wastage  )
SELECT DepStockID, STK.StockCode, STK.StockDescription, Strength, DepSellingQty,DepSplitQty, DepSplitLength, DepSplitWidth, DepSplitHeight, SplitType, IsSplittable, Wastage  
FROM AccStock STK
LEFT JOIN AccSTOCK_Dep STKD
ON STK.Stockid = STKD.DepStockID  
WHERE STKD.Pristockid = @StockID

DECLARE @DocID as int
DECLARE @CurrentID as int
DECLARE @FromContainerID int
DECLARE @IsRepairJob bit
DECLARE @NewLineID as bigint
DECLARE @NewStockID as bigint
DECLARE @NewQty as float
DECLARE @NewOriginalQty as float
DECLARE @NewSplitQty as float
SET @DocID = (SELECT Top 1 DocID FROM AccMANUFACTURE_MATERIALS WHERE LineID = @LineID )
SET @IsRepairJob = (SELECT count(docID) FROM AccMANUFACTURE WHERE DocID = @DocID AND RaisedByDocType = 'Job')
SET @FromContainerID = (SELECT Top 1 cast(isnull(custvalue,'0') as int) FROM CRMSetup where [Description] = 'Manufacturing' and [Variable] = CASE WHEN @IsRepairJob = 1 THEN 'RepairContainer' ELSE 'InputContainer' END)
SET @CurrentID  = 0


WHILE @CurrentID < (SELECT isnull(MAX(ID),0) FROM @StkTable)
BEGIN
SET @CurrentID = @CurrentID + 1
SET @Ranking = ISNULL(@Ranking,0) + 1

DELETE FROM @ReturnedIDs
INSERT INTO AccMANUFACTURE_MATERIALS (DocID, StockID, StockCode, StockDescription, ComponentOfLineID , FromContainerID, Ranking, Qty, Splitqty, SplitLength, SplitWidth, SplitHeight, OriginalQty )
OUTPUT INSERTED.LineID
    INTO @ReturnedIDs
SELECT
@DocID,
STK.StockID,
STK.StockCode,
STK.StockDescription,
@LineID as [ComponentOfLineID],
@FromContainerID as [FromContainer],
@Ranking as [Ranking],
CASE WHEN @IsRepairJob = 1 THEN 0 ELSE @Qty * (Stk.DepSellingQTY / CASE WHEN isnull(Stk.Strength,0) / 100 = 0 THEN 1 ELSE isnull(Stk.Strength ,0) / 100 END * CASE WHEN isnull(Stk.Wastage,0) = 0 THEN 1 ELSE isnull(Stk.Wastage,0) END) END as [Qty],
CASE WHEN STK.IsSplittable = 1 THEN  @SplitQty * STK.DepSplitQty  END as [SplitQty],
CASE WHEN STK.IsSplittable = 1 AND Stk.SplitType >= 0 THEN @SplitLengthRatio * (Stk.DepSplitLength / 1000) ELSE (Stk.DepSplitLength / 1000)  END  as [SplitLength],
CASE WHEN STK.IsSplittable = 1 AND Stk.SplitType >= 1 THEN @SplitWidthRatio * (Stk.DepSplitWidth / 1000) ELSE (Stk.DepSplitWidth / 1000)  END  as [SplitWidth],
CASE WHEN STK.IsSplittable = 1 AND Stk.SplitType >= 2 THEN @SplitHeightRatio * (Stk.DepSplitHeight  / 1000) ELSE (Stk.DepSplitHeight / 1000)  END  as [SplitHeight],
CASE WHEN @IsRepairJob = 1 THEN @Qty * (Stk.DepSellingQTY / CASE WHEN isnull(Stk.Strength,0) / 100 = 0 THEN 1 ELSE isnull(Stk.Strength ,0) / 100 END * CASE WHEN isnull(Stk.Wastage,0) = 0 THEN 1 ELSE isnull(Stk.Wastage,0) END) END as [OriginalQty]
FROM @StkTable STK
WHERE ID = @CurrentID

--Get the newly created line's ID
SET @NewLineID = (SELECT Top 1 ID FROM @ReturnedIDs )
SET @NewStockID = (SELECT Top 1 stockID FROM @StkTable WHERE ID = @CurrentID )
SET @NewQty = (SELECT Top 1 Qty FROM AccMANUFACTURE_MATERIALS WHERE LineID  = @NewLineID )
SET @NewOriginalQty = (SELECT Top 1 OriginalQty FROM AccMANUFACTURE_MATERIALS WHERE LineID  = @NewLineID )
SET @NewSplitQty = (SELECT Top 1 SplitQty  FROM AccMANUFACTURE_MATERIALS WHERE LineID  = @NewLineID )

--Add Processes
EXEC SP_Manufacture_Add_Process  @NewLineID

--Add Quality Control checklists
EXEC SP_Manufacture_Add_QC  @NewLineID

--Add Component materials
If @IsRepairJob = 1
BEGIN
EXEC SP_Manufacture_Add_Materials  @NewStockID, @NewlineID, @NewOriginalQty , @NewSplitQty , @SplitLengthRatio, @SplitWidthRatio, @SplitHeightRatio, @Ranking
END
    ELSE
    BEGIN
        EXEC SP_Manufacture_Add_Materials   @NewStockID, @NewLineID, @NewQty, @Newsplitqty, @SplitLengthRatio, @SplitWidthRatio, @SplitHeightRatio, @Ranking
    END

--Add Waste materials
EXEC SP_Manufacture_Add_Waste @NewLineID


END
GO