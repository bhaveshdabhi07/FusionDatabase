SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Manufacture_Add_Waste]
(@LineID bigint)

AS

--Created by : Hal Fynn
--Created date : 2017/10/06 15:12
--Last modified : 2017/10/06 15:12

INSERT INTO AccMANUFACTURE_Materials( DocID,StockID, StockCode, StockDescription, ComponentOfLineID, FromContainerID, Ranking, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, isWasted )
SELECT
MM.DocID,
MM.StockID,
MM.StockCode,
MM.StockDescription,
@LineID,
MM.FromContainerID,
MM.Ranking,
MM.Qty * (MM.WastagePerc / 100 ),
MM.SplitQty * (MM.WastagePerc / 100 ),
MM.Splitlength,
MM.SplitWidth,
MM.SplitHeight,
1
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN (SELECT *  FROM AccMANUFACTURE_MATERIALS WHERE ComponentOfLineID = @LineID AND isWasted = 1) M
ON MM.LineID = M.ComponentOfLineID
WHERE MM.LineID = @LineID
AND M.LineID is null
AND isnull(MM.WastagePerc,0) <> 0
GO