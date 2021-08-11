SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Stock_Find_Alternates]
(
@StockID bigint,
@Type int
)

AS


--Created by		: Hal Fynn
--Created date		: 2018/10/12 10:35
--Last modified by	: Hal Fynn
--Last modified date: 2018/10/12 10:35


SELECT Distinct [AlternateStockID]
FROM
(
SELECT  
PriStockID as [AlternateStockID]
FROM AccStock_Option
WHERE DepStockID = @StockID
AND (CASE WHEN @Type = 1 THEN isnull(ISAlternative,0) ELSE isnull(DoNotAutoAdd,0) END) = 1

UNION ALL

SELECT  
DepStockID  as [AlternateStockID]
FROM AccStock_Option
WHERE PriStockID = @StockID
AND (CASE WHEN @Type = 1 THEN isnull(ISAlternative,0) ELSE isnull(DoNotAutoAdd,0) END) = 1
) A
WHERE A.[AlternateStockID] <> @StockID
GO