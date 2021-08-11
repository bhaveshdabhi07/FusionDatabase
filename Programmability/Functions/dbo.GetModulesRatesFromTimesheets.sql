SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE  FUNCTION [dbo].[GetModulesRatesFromTimesheets](@DevApptIDs varchar(4000), @ProjectID INT)
RETURNS VARCHAR(8000)
AS
BEGIN

DECLARE @Return VARCHAR(8000)
DECLARE @Division VARCHAR(255)
DECLARE @Line CURSOR

SET @Return = ''

SET @Line = CURSOR FAST_FORWARD FOR SELECT DISTINCT
  dbo.fnFormatNumber(ISNULL(AccSP.CostPriceEx,0)) AS [ModuleName]
FROM Modules M
INNER JOIN DevAppointment DA ON DA.ModuleID = M.ModuleID
INNER JOIN dbo.split(@DevApptIDs,',') s ON DA.DevApptID = s.val
INNER JOIN AccStockPrice AccSP ON AccSP.StockID = M.StockID
WHERE M.ModuleName <> 'Travel Per Diem' AND M.[Status] IN (SELECT ISNULL(LookupID,0) FROM Lookup WHERE Class LIKE 'modulestatus' AND Value LIKE '%rates%') AND DA.ProjectID = @ProjectID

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