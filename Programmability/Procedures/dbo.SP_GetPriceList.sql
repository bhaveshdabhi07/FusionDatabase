SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GetPriceList] (  
@UserID INT,   
@IsAdmin INT,  
@EntityID INT,   
@PriceCatID INT,  
@StockTypeID INT,   
@StockSubTypeID INT  
)  
AS  
/***************************************************************************  
Created by        :     Bhavesh Dabhi  
Created date      :     2019/04/19  
Last modified by  :     Mubin Saiyed  
Last modified     :     2020/06/04  
  
***************************************************************************/  
  
DECLARE @UserStockTypes VARCHAR(1000)   
DECLARE @UserStockSubTypes VARCHAR(1000)  
if(@StockTypeID  is not null)  
 Begin  
  Set @UserStockTypes=CAST(@StockTypeID as nvarchar(max))  
 end  
else  
 begin  
  Set @UserStockTypes=(SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)  
 end  
  
if(@StockSubTypeID  is not null)  
 Begin  
  Set @UserStockSubTypes=CAST(@StockSubTypeID as nvarchar(max))  
 end  
else  
 Begin  
  Set @UserStockSubTypes=(SELECT TOP 1 ISNULL(Productsubtypes,'') FROM USers WHERE UserID = @UserID)  
 end  
SELECT  
      CONVERT(VARCHAR,ED.EntityDiscountID) +'#'+CONVERT(VARCHAR(50),newID()) AS ID,  
      E.Company as Company,  
      CASE WHEN ISNULL(StockCode,'') = '' THEN 'ALL'  
      ELSE ISNULL(StockCode,'')END as [StockCode],  
      CASE WHEN ISNULL(StockDescription,'') = '' THEN 'ALL'  
      ELSE ISNULL(StockDescription,'')END as [StockDescription],  
      PC.Value as [PriceCategory],  
      DiscountDescription as [DiscountDescription],  
      convert(varchar,cast(DiscountPercent as money),1) +'%' as [Discount],  
      convert(varchar,cast(DiscountFixed as money),1)  as [FixedPrice],  
      convert(varchar,cast(isnull(MinQty,0) as money),1) as [MinQty],  
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)) as money),1) as [CostPrice],  
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [SellingPriceBeforeDiscount],  
      convert(varchar,cast(((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) * ((100 - ISNULL(DiscountPercent,0)) /100 )) as money),1) as [SellingPriceAfterDiscount],s.StockImage  
FROM AccEntityDiscount ED  
JOIN Entity E   
      ON E.EntityID = ED.EntityID  
LEFT JOIN AccEntityDiscountStock EDS   
      ON ED.EntityDiscountID = EDS.EntityDiscountID  
LEFT JOIN AccStock S   
      ON S.stockID = EDS.StockID  
LEFT JOIN AccStockPrice SP  
      ON SP.StockId = S.StockID  
LEFT JOIN Lookup PC   
      ON PC.LookupID = SP.PriceCategoryID  
WHERE (E.EntityID = @EntityID OR ISNULL(@EntityID,0) = 0) AND  
      (SP.PriceCategoryID = @PriceCatID OR ISNULL(@PriceCatID,0) = 0) AND  
   ((CharIndex(',' + convert(varchar, S.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '') AND  
   ((CharIndex(',' + convert(varchar, S.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR @UserStockSubTypes = '') AND  
      (@IsAdmin = 1 OR SP.DivisionId in (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID) OR ISNULL(@USerID,0) = 0)  
GROUP BY   
      ED.EntityDiscountID,  
      E.Company,  
      StockCode,  
      StockDescription,  
      DiscountDescription,  
      DiscountPercent,  
      DiscountFixed,  
      MinQty,  
      ForexDepTotal,  
      CostPriceEx,  
      S.StockID,  
      SP.Markup,  
      PC.Value,  
   s.StockImage  
  
UNION ALL  
  
  
SELECT  
      CONVERT(VARCHAR,0) +'#'+CONVERT(VARCHAR(50),newID()),  
      E.Company,  
      CASE WHEN ISNULL(StockCode,'') = '' THEN 'ALL'  
      ELSE ISNULL(StockCode,'')END as [Stock Code],  
      CASE WHEN ISNULL(StockDescription,'') = '' THEN 'ALL'  
      ELSE ISNULL(StockDescription,'')END as [Stock Description],  
      PC.Value as [Price Category],  
      '' as [Discount Description],  
      convert(varchar,cast(0 as money),1) +'%' as [Discount],  
      convert(varchar,cast(0 as money),1)  as [Fixed Price],  
      convert(varchar,cast(0 as money),1) as [Min Qty],  
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)) as money),1) as [Cost Price],  
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [Selling Price Before Discount],  
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [Selling Price After Discount],  
   s.StockImage  
  
FROM Entity E  
CROSS JOIN AccStock S  
LEFT JOIN AccEntityDiscount ED  
      ON E.EntityID = ED.EntityID  
LEFT JOIN AccEntityDiscountStock EDS   
      ON ED.EntityDiscountID = EDS.EntityDiscountID  
      AND EDS.StockID = S.StockID  
LEFT JOIN AccStockPrice SP  
      ON SP.StockId = S.StockID  
LEFT JOIN Lookup PC   
      ON PC.LookupID = SP.PriceCategoryID  
WHERE (EDS.EntityDiscountStockID IS NULL) AND  
      (E.EntityID = @EntityID OR ISNULL(@EntityID,0) = 0) AND  
      (SP.PriceCategoryID = @PriceCatID OR ISNULL(@PriceCatID,0) = 0) AND  
   ((CharIndex(',' + convert(varchar, S.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '') AND  
   ((CharIndex(',' + convert(varchar, S.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR @UserStockSubTypes = '') AND  
      (@IsAdmin = 1 OR SP.DivisionId in (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID) OR ISNULL(@USerID,0) = 0)  
GROUP BY   
      E.Company,  
      StockCode,  
      StockDescription,  
      DiscountDescription,  
      DiscountPercent,  
      ForexDepTotal,  
      CostPriceEx,  
      S.StockID,  
      SP.Markup,  
      PC.Value,  
   s.StockImage
GO