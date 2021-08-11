SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_Acc_Stock_Price] as

SELECT SP.StockId, SP.StockPriceID, L.Value AS Division, LL.Value as [PriceCategory],E.Company as [Supplier],
CAST(isnull(CostPriceEx,0) AS decimal(18,2)) as [BulkCostPrice],
case when isnull(SoldByToPurchasedByRatio,0)= 0  then 0  else
CAST(isnull(CostPriceEx,0) / isnull(SoldByToPurchasedByRatio,1) AS decimal(18,2)) end as [UnitCostPrice],
CAST((isnull(markup,0) - (case when isnull(markup,0) <= 0 then 0 else 1 end)) * 100 AS decimal(18,2)) as [Markup] ,
CAST(isnull(SellingPriceEx,0) AS decimal(18,2)) as [UnitSellingPrice]
FROM AccStockPrice SP
LEFT JOIN Lookup L ON SP.divisionID = L.LookupID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock ) STK ON SP.StockID = STK.StockID
LEFT JOIN Lookup LL ON SP.PriceCategoryID = LL.LookupId
LEFT JOIN (SELECT EntityID, Company FROM Entity) E ON SP.SupplierID = E.EntityID



GO