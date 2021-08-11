SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_RPT_Assets] (@Date datetime)
AS


SELECT 
	SerialNo as [Asset Code],
	cast(SalvageValue as money) as [Salvage Value],
	cast( A.Cost - isnull(DepExpense,0) as Money) as [Book Value],
	 Lifespan - DATEDIFF(M, DateAquired, @Date) as [Remaining Periods]
FROM AccAsset A WITH(NOLOCK)
LEFT JOIN (SELECT AssetID,sum(DepExpense) as [DepExpense] FROM AccASSETDETAIL WITH(NOLOCK) WHERE SchedDate <= @Date GROUP BY AssetID) AD
ON A.AssetID = AD.AssetID
where ISNULL(DisposalDate, '2000/01/01') > '1900/01/01' AND ISNULL(DisposalDate, '2000/01/01') < @Date
GO