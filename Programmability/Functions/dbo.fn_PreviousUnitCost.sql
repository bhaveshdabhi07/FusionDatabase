SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fn_PreviousUnitCost]
(
	@StockID bigint,
	@ContainerID int,
	@adjustdate datetime 
)
RETURNS money
AS
BEGIN
	DECLARE @price AS Money = (
	SELECT TOP 1 
		LastUnitPrice 
	FROM AccStockControlValuation
	WHERE StockID = @StockID
	AND ContainerID = @ContainerID
	AND AdjustDate < @AdjustDate
	AND AdjustQty > 0
	ORDER BY AdjustDate DESC
	)
	RETURN @price;
END;
GO