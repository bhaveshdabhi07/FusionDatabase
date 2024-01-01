SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Discount_Report] (@UserID INT, @IsAdmin INT, @DivID INT, @entityID INT, @StockCode VARCHAR(100), @StockDescription VARCHAR(100), @StockTypeID VARCHAR(max), @StockSubTypeID INT, @PriceCatID INT)
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2019/01/21
Last modified by  :     Dylan Auton
Last modified     :     2019/01/21

***************************************************************************/

--TEST VARS
--DECLARE @UserID INT
--DECLARE @IsAdmin INT
--DECLARE @DivID INT
--DECLARE @entityID INT
--DECLARE @StockCode VARCHAR(100)
--DECLARE @StockDescription VARCHAR(100)
--DECLARE @StockTypeID INT
--DECLARE @StockSubTypeID INT
--DECLARE @PriceCatID INT

--SET @UserID = 1
--SET @IsAdmin = 1
--SET @DivID = 1
--SET @entityID = 0
--SET @StockCode = 'PRI001'
--SET @StockDescription = ''
--SET @StockTypeID = '1;2;3'
--SET @StockSubTypeID = 0
--SET @PriceCatID = 0

DECLARE @UserStockTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)

SELECT
      CONVERT(VARCHAR,ED.EntityDiscountID) +'#'+CONVERT(VARCHAR(50),newID()) AS ID,
      E.Company as Company,
      CASE WHEN ISNULL(StockCode,'') = '' THEN 'ALL'
      ELSE ISNULL(StockCode,'')END as [StockCode],
      CASE WHEN ISNULL(StockDescription,'') = '' THEN 'ALL'
      ELSE ISNULL(StockDescription,'')END as [StockDescription],
      Div.Value as [Division],
      PC.Value as [PriceCategory],
  ST.Value as [Type],
  S.StockType AS [TypeID],
      DiscountDescription as [DiscountDescription],
      convert(varchar,cast(DiscountPercent as money),1) +'%' as [Discount],
      convert(varchar,cast(DiscountFixed as money),1)  as [FixedPrice],
      convert(varchar,cast(isnull(MinQty,0) as money),1) as [MinQty],
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)) as money),1) as [CostPrice],
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [SellingPriceBeforeDiscount],
      convert(varchar,cast(((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) * ((100 - ISNULL(DiscountPercent,0)) /100 )) as money),1) as [SellingPriceAfterDiscount]
FROM AccEntityDiscount ED
LEFT JOIN Entity E
      ON E.EntityID = ED.EntityID
LEFT JOIN AccEntityDiscountStock EDS
      ON ED.EntityDiscountID = EDS.EntityDiscountID
LEFT JOIN AccStock S
      ON S.stockID = EDS.StockID
LEFT JOIN AccStockPrice SP
      ON SP.StockId = S.StockID
LEFT JOIN Lookup Div
      ON Div.LookupID = SP.DivisionId
LEFT JOIN Lookup PC
      ON PC.LookupID = SP.PriceCategoryID
LEFT JOIN Lookup ST
  ON ST.LookupID = S.StockType
WHERE
      (isnull(S.stockcode,'All') like '%' + @StockCode + '%' OR S.Barcode like '%' + @StockCode + '%'  OR ISNULL(@StockCode,'') = '') AND
  (isnull(S.StockDescription,'All') like '%' + @StockDescription + '%' OR ISNULL(@StockDescription,'') = '') AND
      (E.EntityID = @entityID OR ISNULL(@entityID,0) = 0) AND
  ((CharIndex(',' + convert(varchar, S.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '') AND
      (@StockTypeID like '%;' + cast(S.StockType as varchar(20)) + ';%' OR ISNULL(@StockTypeID,'') = '') AND
  
      (S.SubTypeID = @StockSubTypeID OR ISNULL(@StockSubTypeID,0) = 0) AND
      (SP.PriceCategoryID = @PriceCatID OR ISNULL(@PriceCatID,0) = 0) AND
      (SP.DivisionId = @DivID OR ISNULL(@DivID,0) = 0) AND
      (SP.DivisionId in (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID) OR ISNULL(@USerID,0) = 0 OR @IsAdmin = 1)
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
      Div.Value,
      PC.Value,
  ST.Value,
  S.StockType

UNION ALL


SELECT
      CONVERT(VARCHAR,0) +'#'+CONVERT(VARCHAR(50),newID()),
      E.Company,
      CASE WHEN ISNULL(StockCode,'') = '' THEN 'ALL'
      ELSE ISNULL(StockCode,'')END as [Stock Code],
      CASE WHEN ISNULL(StockDescription,'') = '' THEN 'ALL'
      ELSE ISNULL(StockDescription,'')END as [Stock Description],
      Div.Value as [Division],
      PC.Value as [Price Category],
  ST.Value as [Type],
  S.StockType AS [TypeID],
      '' as [Discount Description],
      convert(varchar,cast(0 as money),1) +'%' as [Discount],
      convert(varchar,cast(0 as money),1)  as [Fixed Price],
      convert(varchar,cast(0 as money),1) as [Min Qty],
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)) as money),1) as [Cost Price],
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [Selling Price Before Discount],
      convert(varchar,cast((max(isnull(ForexDepTotal, CostPriceEx) / S.SoldByToPurchasedByRatio)* (1 + ISNULL(SP.Markup,0)/100)) as money),1) as [Selling Price After Discount]

FROM Entity E
CROSS JOIN AccStock S
LEFT JOIN AccEntityDiscount ED
      ON E.EntityID = ED.EntityID
LEFT JOIN AccEntityDiscountStock EDS
      ON ED.EntityDiscountID = EDS.EntityDiscountID
      AND EDS.StockID = S.StockID
LEFT JOIN AccStockPrice SP
      ON SP.StockId = S.StockID
LEFT JOIN Lookup Div
      ON Div.LookupID = SP.DivisionId
LEFT JOIN Lookup PC
      ON PC.LookupID = SP.PriceCategoryID
LEFT JOIN Lookup ST
  ON ST.LookupID = S.StockType
WHERE
      (EDS.EntityDiscountStockID IS NULL) AND
      (isnull(S.stockcode,'All') like '%' + @StockCode + '%' OR S.Barcode like '%' + @StockCode + '%'  OR ISNULL(@StockCode,'') = '') AND
  (isnull(StockDescription,'All') like '%' + @StockDescription + '%' OR ISNULL(@StockDescription,'') = '') AND
      (E.EntityID = @entityID OR ISNULL(@entityID,0) = 0) AND
  ((CharIndex(',' + convert(varchar, S.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '') AND
      (--S.StockType = @StockTypeID
  @StockTypeID like '%;' + cast(S.StockType as varchar(20)) + ';%' OR ISNULL(@StockTypeID,'') = '') AND

      (S.SubTypeID = @StockSubTypeID OR ISNULL(@StockSubTypeID,0) = 0) AND
      (SP.PriceCategoryID = @PriceCatID OR ISNULL(@PriceCatID,0) = 0) AND
      (SP.DivisionId = @DivID OR ISNULL(@DivID,0) = 0) AND
      (SP.DivisionId in (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID) OR ISNULL(@USerID,0) = 0 OR @IsAdmin = 1)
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
      Div.Value,
      PC.Value,
  ST.Value,
   S.StockType
GO