SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create  FUNCTION [dbo].[GetResourcePriceFromExpense](@StartDate VARCHAR(20), @EndDate VARCHAR(20), @ProjectID AS INT)
RETURNS VARCHAR(8000)
AS
BEGIN

DECLARE @Return VARCHAR(8000)
DECLARE @Division VARCHAR(255)
DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT DISTINCT
  ISNULL(AccSP.CostPriceEx, '') AS [CostPriceEx]
FROM EXPENDITURE_MASTER EM
INNER JOIN AccStock AccS
  ON AccS.StockID = EM.StockID
INNER JOIN AccStockPrice AccSP
  ON AccSP.StockID = AccS.StockID
INNER JOIN Lookup L
  ON L.LookupID = AccS.StockType
WHERE L.Value NOT LIKE 'Additional Costs'
AND L.Value NOT LIKE 'Rates'
AND (EM.DateCreated BETWEEN @StartDate AND @EndDate)
AND (EM.ProjectID = @ProjectID)

OPEN @Line

FETCH NEXT FROM @Line INTO @Division

WHILE @@FETCH_STATUS = 0 BEGIN
SET @Return = @Return + @Division + ', '
FETCH NEXT FROM @Line INTO @Division
END

CLOSE @Line
DEALLOCATE @Line

IF @Return <> '' BEGIN
SET @Return = LTRIM(@Return)
SET @Return = RTRIM(@Return)
SET @Return = SUBSTRING(@Return, 0, LEN(@Return))
END

RETURN @Return
END
GO