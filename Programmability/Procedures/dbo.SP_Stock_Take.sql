SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Stock_Take] 
(
@Date datetime,
@StockID bigint,
@ContainerID int,
@DivisionID int,
@StockCode varchar (4000),
@StockDescription varchar (4000),
@BarCode varchar (4000)
)

AS

--Created by	:	Hal Fynn
--Created date	:	2017/10/09 09:52
--Last modified	:	2017/10/13 12:50

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @StockCount as table
(
StockID Bigint,
ContainerID int,
DivisionID int,
ProjectID int,
StockBatchID bigint,
SerialNumber varchar(255),
QtyInContainer float,
SplitQty float,
SplitLength float,
SplitWidth float,
SplitHeight float
)


--Get actual quantities in containers
INSERT INTO @StockCount (StockID,ContainerID,DivisionID, QtyInContainer ,ProjectID,StockBatchID, SerialNumber, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT SC.StockID, 
ContainerID,
SC.DivisionID,
SC.Qty * SC.Ratio,
SC.ProjectID, SC.StockBatchID, SC.SerialNumber,
 SplitQty,[Length] , [Width], [Height]
FROM AccStockControl SC
WHERE SC.AdjustDate  <= @Date

--FINAL REPORT
SELECT 
S.StockID,
S.ContainerID,
S.DivisionID,
S.StockBatchID,
isnull(LC.Value,'All') as [Container],
STK.DefaultBinName as [Bin],
LT.Value as [Type],
LST.Value as [SubType],
STK.StockCode as [Code],
STK.StockDescription as [Description],
STK.Barcode,
isnull(STK.RequiresScanning ,0) as [RequiresScanning],
isnull(STK.RequiresBatchNo ,0) as [RequiresBatchNo],
isnull(STK.IsSplittable,0) as [IsSplittable],
isnull(STK.SplitType,0) as [SplitType],
isnull(S.SerialNumber,'All') as [SerialNumber],
isnull(SB.BatchNumber,'All') as [BatchNumber],
CASE WHEN STK.IsSplittable = 1 THEN Sum(isnull(S.SplitQty,0)) ELSE null END as [Pieces],
convert(varchar,round(isnull(S.SplitLength,STK.[Length]) ,4)) +'m x ' + convert(varchar,round(isnull(S.SplitWidth,STK.[Width]),4)) + 'm x ' + convert(varchar,round(isnull(S.SplitHeight,STK.[Height]),4))   +'m' as [Dimensions],
LUOM.Value as [Unit],
SUM(isnull(S.QtyInContainer,0)) as [QtyInContainer],
0.00 as [QtyObserved],
0 - SUM(isnull(S.QtyInContainer,0)) as [Variance],
isnull(STK.LeadTime,0) as [LeadTime]
FROM @StockCount S
LEFT JOIN (SELECT StockID,StockCode,StockDescription,StockType,SubTypeID,JournalID, DefaultbinName, 
		PurchasedBy, SoldBy, IsTangible, IsSplittable, SplitType, Barcode, LeadTime, 
		[Length]/1000 as [Length], [Width]/1000 as [Width], [Height] /1000 as [Height],
		RequiresBatchNo, RequiresScanning 
		FROM AccStock) STK
	ON S.StockID = STK.StockID
LEFT JOIN LinkLookup LC
	ON S.ContainerID = LC.LinkLookupID
LEFT JOIN Lookup LT 
	ON STK.StockType = LT.LookupID
LEFT JOIN Lookup LST 
	ON STK.SubTypeID  = LST.LookupID
LEFT JOIN (SELECT * FROM AccStockBatch) SB
	ON S.StockBatchID = SB.StockBatchID
LEFT JOIN Lookup LUOM
	ON STK.SoldBy = LUOM.LookupID
WHERE STK.IsTangible = 1
AND (S.StockID = @StockID OR isnull(@StockID,0) = 0)
AND (S.ContainerID = @ContainerID OR ISNULL(@ContainerID,0) = 0 )
AND (S.DivisionID = @DivisionID OR isnull(@DivisionID,0) = 0)
AND (STK.StockCode like '%' + @StockCode + '%' OR isnull(@StockCode,'') = '')
AND (STK.StockDescription like '%' + @StockDescription + '%' OR isnull(@StockDescription,'') = '')
AND (STK.Barcode like '%' + @BarCode + '%' OR isnull(@BarCode,'') = '')

GROUP BY S.StockID,S.StockBatchID,S.DivisionID, LC.Value,STK.DefaultBinName, LT.Value, LST.Value,STK.StockCode, STK.StockDescription, STK.Barcode,LUOM.Value,STK.LeadTime,S.ContainerID,
isnull(S.SerialNumber,'All'), isnull(SB.BatchNumber,'All'),
STK.IsSplittable,isnull(S.SplitLength,STK.[Length]),isnull(S.SplitWidth,STK.[Width]),isnull(S.SplitHeight,STK.[Height]) ,
isnull(STK.IsSplittable,0),isnull(STK.SplitType,0),isnull(STK.RequiresScanning ,0),isnull(STK.RequiresBatchNo  ,0)


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO