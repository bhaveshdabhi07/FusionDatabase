SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Add_BOM]
(
@StockID bigint,
@Qty float,
@ComponentOfLineID bigint,
@DocID int,
@UserID int,
@FromDocID int,
@FromDocType varchar(500)
)

AS


--Created by : Hal Fynn
--Created date : 2017/10/06 13:21
--Last modified : 2017/10/07 13:49


/*
DECLARE @StockID as bigint
DECLARE @Qty as float
DECLARE @ComponentOfLineID as Bigint
DECLARE @DocID as int
DECLARE @UserID as int
DECLARE @FromDocID as int
DECLARE @FromDocType as varchar(500)

SET @StockID = 28
SET @FromDocID = 0
SET @FromDocType = ''
SET @DocID = 51
SET @UserID = 1
*/


DECLARE @ReturnedIDs as Table
(ID bigint)


--Create a new manufacturing job if no exisitng @DocID was supplied
IF @DocID = 0
BEGIN
IF @FromDocID = 0
BEGIN
INSERT INTO AccMANUFACTURE ( CreatedBy, DateCreated, DivisionID, CustomerDueDate )
OUTPUT INSERTED.DocID
        INTO @ReturnedIDs
SELECT Top 1 UserID, GETDATE(), DefaultDivisionID, GETDATE() FROM Users where UserID = @UserID
END
IF @FromDocID <> 0
BEGIN
INSERT INTO AccMANUFACTURE ( RaisedByDocID, RaisedByDocType, CreatedBy, DateCreated, DivisionID, EntityID, ProjectID,ExtJobNo, CustomerDueDate )
OUTPUT INSERTED.DocID
        INTO @ReturnedIDs
SELECT @FromDocID, @FromDocType, @UserID, GETDATE(),A.DivisionID, A.EntityID, A.ProjectID, A.ClientPO, A.DueDate  
FROM (
  SELECT Top 1 DocID, DocType, ClientPO,DivisionID, EntityID, ProjectID, DueDate  FROM DEBTOR_MASTER WHERE DocType = @FromDocType  AND DocID = @FromDocID
  UNION ALL
  SELECT Top 1 ProjectID, 'Job' as [DocType], ClientPO,DivID, EntityID, ProjectID, DateEnd  FROM Projects WHERE 'Job' = @FromDocType  AND ProjectID = @FromDocID
) A
END
SET @DocID = (SELECT Top 1 ID FROM @ReturnedIDs)
END


DECLARE @LineID as bigint
DECLARE @FromContainerID as bigint
DECLARE @ToContainerID as bigint
DECLARE @NewOriginalQty as float
DECLARE @NewSplitQty as float
DECLARE @SplitLengthRatio as float
DECLARE @SplitWidthRatio as float
DECLARE @SplitHeightRatio as float

SET @ToContainerID = (SELECT Top 1 cast(isnull(custvalue,'0') as int) FROM CRMSetup where [Description] = 'Manufacturing' and [Variable] = CASE WHEN @FromDocType = 'Job' THEN 'RepairContainer' ELSE 'OutputContainer' END)
SET @FromContainerID = (SELECT Top 1 cast(isnull(custvalue,'0') as int) FROM CRMSetup where [Description] = 'Manufacturing' and [Variable] = CASE WHEN @FromDocType = 'Job' THEN 'RepairContainer' ELSE 'InputContainer' END)


DELETE FROM @ReturnedIDs

--Add first level (main) stock item
INSERT INTO AccMANUFACTURE_MATERIALS(DocID, StockID, StockCode, StockDescription, Qty, QtyForRepair, OriginalQty, SplitQty, SplitLength, SplitWidth, SplitHeight, FromContainerID, ToContainerID, ComponentOfLineID, Ranking)
OUTPUT INSERTED.LineID
INTO @ReturnedIDs
SELECT
@DocID,
@StockID,
STK.StockCode,
STK.StockDescription,
CASE WHEN @FromDocType = 'Job' THEN 0 ELSE @Qty END as [Qty],
CASE WHEN @FromDocType = 'Job' THEN 0 ELSE null END as [QtyForRepair],
CASE WHEN @FromDocType = 'Job' THEN @Qty ELSE null END as [OriginalQty],
CASE WHEN isnull(STK.IsSplittable,0) = 1 THEN @Qty ELSE null END as [SplitQty],
CASE WHEN isnull(STK.IsSplittable,0) = 1 AND isnull(STK.SplitType,0) >= 0 THEN STK.[Length] / 1000.00 ELSE null END as [SplitLength],
CASE WHEN isnull(STK.IsSplittable,0) = 1 AND isnull(STK.SplitType,0) >= 1 THEN STK.[Width] / 1000.00 ELSE null END as [SplitWidth],
CASE WHEN isnull(STK.IsSplittable,0) = 1 AND isnull(STK.SplitType,0) >= 2 THEN STK.[Height] / 1000.00 ELSE null END as [SplitHeight],
CASE WHEN isnull(@ComponentOfLineID,0) <> 0 THEN @FromContainerID ELSE null END,
CASE WHEN isnull(@ComponentOfLineID,0) = 0 THEN @ToContainerID ELSE null END,
ISNULL(@ComponentOfLineID,0),
isnull((SELECT Top 1 Ranking FROM AccMANUFACTURE_MATERIALS WHERE LineID = @ComponentOfLineID),0)  + 1 as [Ranking]
FROM AccStock STK
Where STK.StockID = @StockID

--Calculate the ratio of split dimensions to adjust component items by when adding them...
SET @LineID = (SELECT Top 1 ID FROM @ReturnedIDs)
SET @SplitLengthRatio = (SELECT CASE WHEN isnull(STK.[Length],0) <> 0 THEN MM.splitLength / (STK.[Length]/1000)  ELSE null END  FROM AccMANUFACTURE_MATERIALS MM LEFT JOIN AccStock STK ON MM.StockID = STK.StockID WHERE MM.LineID =@LineID  )
SET @SplitWidthRatio = (SELECT CASE WHEN isnull(STK.[Width],0) <> 0 THEN MM.SplitWidth / (STK.[Width]/1000)  ELSE null END  FROM AccMANUFACTURE_MATERIALS MM LEFT JOIN AccStock STK ON MM.StockID = STK.StockID WHERE MM.LineID =@LineID  )
SET @SplitHeightRatio = (SELECT CASE WHEN isnull(STK.[Height],0) <> 0 THEN MM.splitHeight / (STK.[Height]/1000)  ELSE null END  FROM AccMANUFACTURE_MATERIALS MM LEFT JOIN AccStock STK ON MM.StockID = STK.StockID WHERE MM.LineID =@LineID  )


--Add Processes
EXEC SP_Manufacture_Add_Process  @LineID
--Add Quality Control checklists
EXEC SP_Manufacture_Add_QC  @LineID
--Add Component materials
EXEC SP_Manufacture_Add_Materials @Stockid, @LineID, @Qty,@NewSplitQty, @SplitLengthRatio, @SplitWidthRatio,@SplitHeightRatio, 1
--Add Waste materials
EXEC SP_Manufacture_Add_Waste @LineID
--Save Process steps
GO