SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[InsertTransportCost]
(
	@TransportCost TransportCost readonly
)
AS
BEGIN
	--Insert
	insert into AccTranportCost (XAxisZoneID,YAxizZoneID,CostPriceEx,TransportTypeID)
	select uv.XAxisZoneID,uv.YAxizZoneID,uv.CostPriceEx,uv.TransportTypeID from @TransportCost uv
	where uv.TransportCostID = 0

	--update
	UPDATE AccTranportCost 
	SET XAxisZoneID = uv.XAxisZoneID,YAxizZoneID = uv.YAxizZoneID,CostPriceEx = uv.CostPriceEx,TransportTypeID = uv.TransportTypeID
	FROM @TransportCost AS uv
	join AccTranportCost tc on uv.TransportCostID=tc.TransportCostID
	where uv.TransportCostID != 0 AND tc.TransportCostID = uv.TransportCostID
END
GO