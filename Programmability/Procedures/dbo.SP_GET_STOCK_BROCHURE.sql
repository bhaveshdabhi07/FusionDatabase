SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_GET_STOCK_BROCHURE] (@StockID INT, @FileName VARCHAR(1000))
AS


/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/10/26
Last modified by  :     Dylan Auton
Last modified     :     2018/10/26

***************************************************************************/


--TEST VARS

--DECLARE @StockID INT
--DECLARE @FileName VARCHAR(1000)

--SET @StockID = 28
--SET @FileName  = 'Schematic'


SELECT  TOP 1
BrochurePath
FROM AccStockBrochure
WHERE
StockID = @StockID
AND FileName = @FileName
GO