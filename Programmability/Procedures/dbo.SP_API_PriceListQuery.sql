SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_API_PriceListQuery] 
(
@UserID bigint, @FilterPriceListID bigint , @FilterDivisionID bigint, @FilterPriceCategoryID bigint, @FilterResourceID bigint
)
AS
--Created by : Hal Fynn
--Created date : 2018/07/03 15:18
--Last modified by : Hal Fynn
--Last modified : 2018/07/03 15:18

SELECT 
SP.StockPriceID as [PriceListID],
SP.PriceCategoryID As [PriceCategoryID],
LPC.Value as [PriceCategory],
SP.DivisionID as [DivisionID],
LD.Value as [Division],
EPS.EntityID as [PreferredSupplierID],
EPS.Company as [PreferredSupplierName],
STK.StockID  as [ResourceID],
STK.StockCode as [ResourceCode],
STK.StockDescription  as [ResourceDescription],
isnull(SP.ValidFrom,'1900/01/01')  as [ValidFromDate], 
isnull(SP.ValidTo, '9999/12/31')  as [ValidToDate],
isnull(SP.CostPriceEx,0)  as [BulkCostPriceEx],
isnull(SP.CostPriceEx,0) / isnull(STK.SoldByToPurchasedByRatio,1) as [UnitCostPriceEx],
CASE WHEN isnull(SP.UseCostPlusMethod,0) = 1 
	THEN  (isnull(SP.Markup,1)  - 1) *100.00
	ELSE CASE WHEN isnull(SP.CostPriceEx,0) / isnull(STK.SoldByToPurchasedByRatio,1) <> 0 
	THEN  ((isnull(SP.SellingPriceEx,0) / (isnull(SP.CostPriceEx,0) / isnull(STK.SoldByToPurchasedByRatio,1))) -1 ) *100
	ELSE 0 
	END
END as [MarkupPercentage],
isnull(SP.SellingPriceEx,0)  as [UnitSellingPriceEx],
isnull(SP.MinSellingPriceEx,0) as [MinimunSellingPriceEx],
isnull(SP.UseCostPlusMethod,0)  as [UsesCostPlusMarkup] 
FROM AccStockPrice SP
LEFT JOIN (SELECT StockID, StockCode, StockDescription, SoldByToPurchasedByRatio   FROM AccStock  ) STK
	ON SP.StockId = STK.StockID 
LEFT JOIN (SELECT * FROM Lookup) LPC
	ON SP.PriceCategoryID = LPC.LookupID
LEFT JOIN (SELECT * FROM Lookup) LD
	ON SP.DivisionID = LD.LookupID
LEFT JOIN (SELECT EntityID, Company FROM Entity) EPS
	ON SP.SupplierID = EPS.EntityID 
WHERE getdate() BETWEEN SP.ValidFrom AND SP.ValidTo 
AND ( SP.StockPriceId = @FilterPriceListID  OR @FilterPriceListID  = 0)
AND ( SP.DivisionID IN (SELECT DivisionID FROM UserDivisions where UserID = @UserID ))
AND ( SP.DivisionId = @FilterDivisionID OR isnull(@FilterDivisionID,0) = 0)
AND ( SP.PriceCategoryID = @FilterPriceCategoryID OR isnull(@FilterPriceCategoryID,0) = 0)
AND ( SP.StockID = @FilterResourceID  OR isnull(@FilterResourceID ,0) = 0)
GO