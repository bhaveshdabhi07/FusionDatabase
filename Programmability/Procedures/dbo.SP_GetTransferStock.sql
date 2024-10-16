SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetTransferStock]
( 
	@ContainerID as int,
	@SourceNo varchar(max),
	@PigTailNo varchar(max)
)
AS
BEGIN

	SELECT	SC.StockID, STK.StockCode, STK.StockDescription, sum(SC.Qty * SC.Ratio) as [Qty], isnull(SC.SerialNumber ,'') as [SerialNumber],
			SC.StockBatchID, isnull(SB.BatchNumber,''), isnull(STK.RequiresBatchNo,0) as [RequiresBatchNo], isnull(STK.RequiresScanning,0) as [RequiresScanning],
			e.Company as LinkedCompany
	FROM AccStockControl SC
	LEFT JOIN AccStock STK ON SC.StockID = STK.StockID
	LEFT JOIN AccStockBatch SB ON SC.StockBatchID = SB.StockBatchID 
	LEFT JOIN LinkLookup ll ON ContainerID = ll.LinkLookupID
	LEFT JOIN Entity e ON ll.LocationID = e.EntityID
	WHERE SC.ContainerID = @ContainerID 
	--AND (((@SourceNo IS NOT NULL OR @PigTailNo IS NOT NULL) AND SC.StockID IN (select am.StockID from AccMANUFACTURE_MATERIALS am where (@PigTailNo IS NULL OR am.Additional2 LIKE '%'+@PigTailNo+'%') AND (@SourceNo IS NULL OR am.Additional4 LIKE '%'+@SourceNo+'%')))
	--OR (@SourceNo IS NULL AND @PigTailNo IS NULL))
	GROUP BY	SC.StockID,STK.StockCode,STK.StockDescription,isnull(SC.SerialNumber ,''), SC.StockBatchID,
				isnull(SB.BatchNumber,''),isnull(STK.RequiresBatchNo,0),isnull(STK.RequiresScanning,0),
				e.Company
			
	HAVING sum(SC.Qty * SC.Ratio) > 0

END
GO