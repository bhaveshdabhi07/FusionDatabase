SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Create_Stock_Transfer_From_Availability]
(@CreatedBy int,
@ProjectId int,
@StockID bigint,
@FromContainerID int,
@ToContainerID int,
@QTY float)
AS

----------------------------------------------
--Created By		:	Freddy Schlechter
--Created Date		:	2021/04/20

----------------------------------------------
----TestParams
--DECLARE @CreatedBy int = 1
--DECLARE @ProjectId int = 1019
--DECLARE @StockID int = 61
--DECLARE @FromContainerID int = 1
--DECLARE @ToContainerID int = 86
--DECLARE @QTY float = 1

DECLARE @EntityID int = (Select Top 1 EntityID From Projects Where ProjectID = @ProjectId)

Insert Into EXPENDITURE_MASTER (CreatedBy,DateCreated,DateCompleted,DocType,DocStatus,ClientID,StockID,StockCode,StockDescription,Currency,ROE,QTY,CostPriceEx,TaxTypeID,Tax,FromContainerID,ToContainerID,DivisionID,ProjectID,ProcessedBy)
Values 
(@CreatedBy,
GetDate(),
GetDate(),
'Stock Transfer',
'Open',
@EntityId,
@StockID,
(Select Top 1 StockCode From AccStock Where StockID = @StockID),
(Select Top 1 StockDescription From AccStock Where StockID = @StockID),
(Select Top 1 Currency From ExchangeRates Where IsDefault = 1),
(Select Top 1 Rate From ExchangeRates Where IsDefault = 1),
@QTY,
ISNULL((Select MAX(LastUnitPrice) From AccStockControlValuation Where AdjustQty > 0 AND StockID = @StockID),(Select Top 1 CostPriceEx From AccStockPrice Where StockID = @StockID)),
(Select Top 1 TaxTypeID From Job_Stock Where DocID = @PRojectID AND StockID = @StockID),
(Select Top 1 Tax From Job_Stock Where DocID = @PRojectID AND StockID = @StockID),
@FromContainerID,
@ToContainerID,
(Select Top 1 DivID From Projects where ProjectID = @ProjectId),
@ProjectId,
@CreatedBy)
GO