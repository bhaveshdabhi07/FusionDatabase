SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GET_STOCK_DISCOUNT_LIST]
@EntityID int,
@PriceCategoryID nvarchar(max)
AS


IF OBJECT_ID('tempdb..#EntityDiscounts') IS NOT NULL DROP TABLE #EntityDiscounts 

----Get a temp table of applicable discounts 
CREATE TABLE #EntityDiscounts
( 
[StockID] bigint, 
[DiscountPercent] float, 
[DiscountFixed] float,
[Rate] float
) 

INSERT INTO #EntityDiscounts 
SELECT STK.StockID, max(DiscountPercent) as [DiscountPercent], max(DiscountFixed) as [DiscountFixed],
ISNULL(ER.Rate,ERR.Rate)
FROM AccEntityDiscount ED 
LEFT JOIN Entity e on ED.EntityID = e.EntityID
LEFT JOIN (SELECT * FROM AccEntityDiscountPriceCategory WHERE (CharIndex(',' + convert(varchar, PriceCategoryID) + ',' ,  ',' + @PriceCategoryID + ',') > 0)) EDPC 
  ON ED.EntityDiscountID = EDPC.EntityDiscountID 
LEFT JOIN (SELECT * FROM AccEntityDiscountStockType) EDST 
  ON ED.EntityDiscountID = EDST.EntityDiscountID 
LEFT JOIN (SELECT * FROM AccEntityDiscountStockSubType ) EDSST 
  ON ED.EntityDiscountID = EDSST.EntityDiscountID 
LEFT JOIN ( SELECT * FROM AccEntityDiscountStock) EDS 
  ON ED.EntityDiscountID = EDS.EntityDiscountID 
LEFT JOIN (SELECT StockID, StockType, SubTypeID FROM AccStock) STK 
  ON (EDST.StockTypeID = STK.StockType OR EDST.StockTypeID = 0) 
  AND (EDSST.StockSubTypeID = STK.SubTypeID OR EDSST.StockSubTypeID = 0) 
  AND (EDS.StockID =STK.StockID OR EDS.StockID = 0) 
LEFT JOIN ExchangeRates ER  
ON E.Currency = ER.ExchangeRateID  
LEFT JOIN ExchangeRates ERR  
ON ERR.IsDefault = 1 AND 1 = 1
where (ED.Entityid = @EntityID) 
AND EDPC.PriceCategoryID is not null 
AND EDST.StockTypeID is not null 
AND EDSST.StockSubTypeID is not null 
AND EDS.StockID is not null 
AND STK.StockID is not null 
AND GetDate() between ED.ValidFrom AND ED.ValidTo 
AND (isnull(DiscountPercent,0) > 0 OR isnull(discountFixed,0) > 0  ) 
AND ((isnull(ED.MinQty,0) <= 1 AND isnull(ED.BreakPointType,1) = 1) OR (isnull(ED.MinAmt,0) <= 0 AND isnull(ED.BreakPointType,1) = 2)) 
GROUP BY STK.StockID,ISNULL(ER.Rate,ERR.Rate)

select * from #EntityDiscounts
GO