SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Line_Item_Updater]
(@DocID bigint, @LineID bigint, @StockCode varchar(max), @qty float, @PriceEx float)
AS
--------------------------------------------
--Created By : Johan Beukes
--Created Date : 2020/09/22
--Modified By :
--Modified Date :
--Comments :
--------------------------------------------
--Test Params
--DECLARE @Type varchar(50) = 'Export'
--DECLARE @DocID bigint = 163

BEGIN

INSERT INTO _TempLineUpdate(DocID,LineID,StockCode,qty,PriceEx)
SELECT
@DocID,
@LineID,
@StockCode,
@qty,
@PriceEx

Update CD
SET QTY = T.QTY,
PriceEx = T.PriceEx
From _TempLineUpdate T
Left Join Creditor_Detail CD
ON T.LineID = CD.LineID
Where CD.DocID = T.DocID AND (CD.QTY <> T.QTY OR CD.PriceEx <> T.PriceEx)

Select
ISNULL(T.StockCode,'') + ' count not be found and was not updated'
From _TempLineUpdate T
Left Join Creditor_Detail CD
ON T.LineID = CD.LineID
Where CD.LineID IS NULL

END
GO