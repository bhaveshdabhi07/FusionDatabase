SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
  create View [dbo].[Acc_Stock_Price] as 
 
 SELECT SP.StockPriceID, L.Value AS Division, LL.Value as [Price Category],E.Company as [Supplier],
dbo.fnFormatNumber(isnull(CostPriceEx,0)) as [Bulk Cost Price],
dbo.fnFormatNumber(isnull(CostPriceEx,0) / isnull(SoldByToPurchasedByRatio,1)) as [Unit Cost Price],
dbo.fnFormatNumber((isnull(markup,0) - (case when isnull(markup,0) <= 0 then 0 else 1 end)) * 100) as [Markup %] ,
dbo.fnFormatNumber(isnull(SellingPriceEx,0)) as [Unit Selling Price]
FROM AccStockPrice SP
LEFT JOIN Lookup L ON SP.divisionID = L.LookupID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock ) STK ON SP.StockID = STK.StockID
LEFT JOIN Lookup LL ON SP.PriceCategoryID = LL.LookupId
LEFT JOIN (SELECT EntityID, Company FROM Entity) E ON SP.SupplierID = E.EntityID
 
GO