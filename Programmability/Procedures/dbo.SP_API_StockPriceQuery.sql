SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_StockPriceQuery]
(
@UserID  int,
@FilterStockID  bigint =0 ,
@FilterStockTypeID  bigint =0 ,
@FilterStockSubTypeID  bigint =0 ,
@FilterContainerID  bigint =0,
@FilterPriceCategoryID  bigint =0 ,
@FilterEntityID  bigint =0,
@FilterTangibleOnly  bit =0,
@FilterAvailableOnly  bit =0,
@IgnoreAvailability bit = 0,
@FilterDescription varchar(500) = ''
)

AS

--Created by : Hal Fynn
--Created date : 2020/03/25 14:13
--Last modified by : Johan Beukes
--Last modified date: 2020/08/04 14:12


--Test Params:
--DECLARE @UserID as int = 1
--DECLARE @FilterStockID as bigint = 0
--DECLARE @FilterStockTypeID as bigint = 0
--DECLARE @FilterStockSubTypeID as bigint = 0
--DECLARE @FilterContainerID as bigint = 1
--DECLARE @FilterPriceCategoryID as bigint = 111
--DECLARE @FilterEntityID as bigint = 55
--DECLARE @FilterTangibleOnly as bit = 0
--DECLARE @FilterAvailableOnly as bit = 0
--DECLARE @IgnoreAvailability as bit = 0
--DECLARE @FilterDescription as varchar(500) = 'test'

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @strWhere AS CHAR(8000)
DECLARE  @CountOfRec as INT
SET @CountOfRec = 0
SET @CountOfRec = (SELECT IsNull(Count(LookupID),0) FROM Lookup where class = 'StockType' AND LookupID in ( SELECT LookupID FROM LookupUsers WHERE UserID=@UserID))


IF OBJECT_ID('tempdb..#Stock') IS NOT NULL DROP TABLE #Stock

CREATE TABLE #Stock
(
StockID bigint,
ContainerID bigint,
StockBatchID bigint,
Container varchar(4000),
[Type] varchar(4000),
[SubType] varchar(4000),
[Code] varchar(4000),
[Description] varchar(4000),
[Barcode] varchar (4000),
SerialNumber varchar(255),
BatchNumber varchar(255),
Pieces float,
Dimensions varchar(1000),
Unit varchar(4000),
QtyInContainer money,
QtyOnSO money,
QtyNeededForManufacture money,
Available money,
QtyOnPO money,
QtyBeingManufactured money,
QtyRequiredOnThisDoc money,
LeadTime float
)
DECLARE @Date as varchar(20)
SET @Date = CONVERT(varchar, getdate(),111) + ' 23:59:59'

--Get a temp table of available stock
IF @IgnoreAvailability = 0
BEGIN
INSERT INTO #Stock
EXEC SP_Stock_Availability @Date,0,1,1,1,0,''
END

--Get a temp table of applicable discounts
DECLARE @EntityDiscounts as Table
(
[StockID] bigint,
[DiscountPercent] float,
[DiscountFixed] float
)
IF isnull(@FilterEntityID ,0) <> 0
BEGIN
INSERT INTO @EntityDiscounts
SELECT STK.StockID, max(DiscountPercent) as [DiscountPercent], max(DiscountFixed) as [DiscountFixed]
FROM AccEntityDiscount ED
LEFT JOIN (SELECT * FROM AccEntityDiscountPriceCategory WHERE (CharIndex(',' + convert(varchar, PriceCategoryID) + ',' ,  ',' + convert(varchar,@FilterPriceCategoryID) + ',') > 0)) EDPC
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
where (ED.Entityid = @FilterEntityID )
AND EDPC.PriceCategoryID is not null
AND EDST.StockTypeID is not null
AND EDSST.StockSubTypeID is not null
AND EDS.StockID is not null
AND STK.StockID is not null
AND GetDate() between ED.ValidFrom AND ED.ValidTo
AND (isnull(DiscountPercent,0) > 0 OR isnull(discountFixed,0) > 0  )
AND ((isnull(ED.MinQty,0) <= 1 AND isnull(ED.BreakPointType,1) = 1) OR (isnull(ED.MinAmt,0) <= 0 AND isnull(ED.BreakPointType,1) = 2))
GROUP BY STK.StockID
END

--Get a temp table of Restricted Stock Types
DECLARE @Restricted as TABLE
(
StockTypeID int,
Allowed bit
)
INSERT INTO @Restricted
SELECT LookupID, 0 FROM Lookup where class ='StockType'

UPDATE @Restricted
SET Allowed = 1
FROM @Restricted R
LEFT JOIN (SELECT * FROM AccEntityStockTypeRestricted WHERE isnull(@FilterEntityID,0) = EntityID ) ESTR
ON R.StockTypeID = ESTR.StockTypeID
WHERE ESTR.StockTypeID is not null

UPDATE @Restricted
SET Allowed = 1
WHERE (SELECT Count(StockTypeID) FROM @Restricted WHERE Allowed =1 ) = 0

INSERT INTO @Restricted
SELECT 0,1 --< this is for any stock that has not been assigned a type

--Final Result set
IF @CountOfRec=0
begin
SELECT distinct convert(varchar,A.StockID) + '#' + convert(varchar,A.ContainerID) + '#' + convert(varchar,A.[PriceCategoryID]) as [ID]   ,A.* FROM (
SELECT
LLC.LinkedTo as [DivisionID],
STK.StockID,
isnull(LLC.LinkLookupID, @FilterContainerID) as [ContainerID],
isnull(LPC.LookupID,@FilterPriceCategoryID ) as [PriceCategoryID],
TT.TaxTypeID,
isnull(SP.ExchangeRateID,ER.ExchangeRateID) as [ExchangeRateID],
SP.UseCostPlusMethod,
STK.StockCode as [Code],
STK.StockDescription as [Description],
LT.Value as [Type],
LST.Value as  [Sub Type],
LLC.Value as [Container],
LPC.Value as [Price Category],
TT.TaxTypeName as [Tax Type],
TT.TaxPercentage as [Tax Percent],
isnull(STK.SoldByToPurchasedByRatio,1)  as [Ratio],
SP.[BulkCostPriceEx] / STK.SoldByToPurchasedByRatio  as [Unit Cost Ex VAT],
SP.BulkCostPriceExForEx   as [Bulk Cost Ex VAT],
SP.SellingPriceEx as [Unit Price Ex VAT],
SP.SellingPriceEx * ((100 - ISNULL(ED.DiscountPercent, 0)) /100 ) as [Nett Price Ex VAT],
SP.MinSellingPriceEx as [Min Unit Price Ex VAT],
ED.DiscountFixed,
case when isnull(ED.DiscountFixed,0) <>0 and isnull(SP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / SP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END  as [Discount Percent],
isnull(QtyInContainer,0) as [Qty On Hand],
isnull(QtyOnSO,0) as [Qty On Sales Order],
isnull(QtyNeededForManufacture,0) as [Qty Needed For Manufacturing],
isnull(Available,0) as [Qty Available],
isnull(QtyBeingManufactured,0) as [Qty Being Manufactured],
isnull(QtyOnPO,0) as [Qty On Purchase Order],
isnull([NextPODate], 'None') as [Next Receive Date],
isnull([NextPOQty],0) * STK.SoldByToPurchasedByRatio as [Next Receive Qty]
FROM AccStock STK
CROSS JOIN (SELECT * FROM LinkLookup where class = 'StockContainer' AND( LinkLookupID = @FilterContainerID OR isnull(@FilterContainerID,0) = 0)) LLC
CROSS JOIN (SELECT * FROM Lookup where class = 'PriceCategory' AND (LookupID = @FilterPriceCategoryID OR isnull(@FilterPriceCategoryID ,0) = 0 )) LPC
CROSS JOIN (SELECT Top 1 * FROM ExchangeRates WHERE IsDefault = 1) ER
LEFT JOIN (SELECT * FROM @Restricted ) R
ON isnull(STK.StockType ,0) = R.StockTypeID
LEFT JOIN (SELECT distinct DivisionID, UserID FROM UserDivisions WHERE UserID = @UserID ) UD
ON LLC.LinkedTo = UD.DivisionID
LEFT JOIN (SELECT * FROM #Stock) S
ON STK.StockID = S.StockID
AND S.ContainerID = LLC.LinkLookupID
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @FilterEntityID ) E
ON E.EntityID = @FilterEntityID
LEFT JOIN AccTaxType TT
ON (isnull(STK.TaxTypeID,E.TaxTypeID) = TT.TaxTypeID OR (isnull(STK.TaxTypeID,isnull(E.TaxTypeID,0)) =0 AND TT.IsDefault = 1))
--Get all price lists
LEFT JOIN (SELECT Max (StockPriceID) as [StockPriceID], StockID, PriceCategoryID, DivisionID  FROM AccStockPrice WHERE GETDATE() BETWEEN ValidFrom AND ValidTo GROUP BY  StockID, PriceCategoryID, DivisionID ) SSP
ON STK.StockID = SSP.StockID AND LLC.LinkedTo = SSP.DivisionId AND LPC.LookupID = SSP.PriceCategoryID
LEFT JOIN ( SELECT StockPriceID,  StockId, CASE WHEN isnull(SP.IsForExDependant,0) = 1 THEN ForexBasePrice * ER.Rate  ELSE CostPriceEx END as [BulkCostPriceEx], CASE WHEN isnull(SP.IsForExDependant,0) = 1 THEN ForexBasePrice  ELSE CostPriceEx END as [BulkCostPriceExForEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], DivisionID, PriceCategoryID, UseCostPlusMethod, ER.ExchangeRateID
FROM AccStockPrice SP
LEFT JOIN ExchangeRates ER
ON (SP.ExchangeRateID = ER.ExchangeRateID AND isnull(SP.IsForExDependant,0) = 1)  ) SP
ON SSP.StockPriceID = SP.StockPriceId
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON STK.StockID = ED.StockID
LEFT JOIN ( SELECT CD.StockID, CM.DivisionID , Sum(CD.Qty) as [NextPOQty],Convert(varchar, min(isnull(CD.ETADate, CM.ETA))) as [NextPODate]
FROM CREDITOR_DETAIL CD
LEFT JOIN  CREDITOR_MASTER CM ON CD.DocID = CM.DocID
WHERE ETA >= @Date  AND DocType = 'Purchase Oder' AND DocStatus  = 'Completed'
GROUP BY CD.StockID, CM.DivisionID
) PO
ON STK.StockID = PO.StockID AND LLC.LinkedTo = PO.DivisionID
LEFT JOIN (SELECT * FROM Lookup where class = 'StockType') LT
ON STK.StockType = LT.LookupID
LEFT JOIN (SELECT * FROM Linklookup where class like 'StockSubType') LST
ON STK.SubTypeID = LST.LinkLookupID
WHERE isnull(STK.IsHidden ,0) = 0
AND UD.DivisionID is not null
AND ((@FilterAvailableOnly = 1 AND S.Available > 0) OR isnull(@FilterAvailableOnly,0) = 0)
AND ((@FilterTangibleOnly = 1 AND STK.IsTangible = 1) OR isnull( @FilterTangibleOnly ,0) = 0 )
AND (@FilterStockID = STK.StockID OR isnull(@FilterStockID,0) = 0)
AND (@FilterStockTypeID = STK.StockType OR isnull(@FilterStockTypeID,0) = 0)
AND (@FilterStockSubTypeID = STK.SubTypeID OR isnull(@FilterStockSubTypeID,0) = 0)
AND (STK.StockDescription LIKE '%' + @FilterDescription + '%' OR STK.StockCode LIKE '%' + @FilterDescription + '%' OR STK.StockDescription IS NULL)
AND R.Allowed = 1



UNION ALL

SELECT  
LLC.LinkedTo as [DivisionID],
- GLC.GLCodeID,
isnull(LLC.LinkLookupID, 0 ) as [ContainerID] ,
isnull(@FilterPriceCategoryID ,0) as [PriceCategoryID],
TT.TaxTypeID,
ER.ExchangeRateID,
0 as [UseCostPlusMethod],
convert(varchar,GLC.GLCode) collate database_default as [Code],
LJ.Value collate database_default  as [Description],
GLC.GLType collate database_default  as [Type],
'' collate database_default  as [SubType],
isnull(LLC.Value,'None') collate database_default  as [Container],
'None' collate database_default  as [PriceCat],
TT.TaxTypeName as [Tax Type],
TT.TaxPercentage as [Tax Percent],
1 as [Ratio],
0 as [Unit Cost Ex VAT],
0 as [Bulk Cost Ex VAT],
0 as [Unit Price Ex VAT],
0 as [Nett Price Ex VAT],
0 as [Min Unit Price Ex VAT],
0 as [Discount Fixed],
0 as [Discount Percent],
0,0,0,0,0,0,'None', 0
FROM AccGLCode GLC
CROSS JOIN (SELECT Top 1 * FROM ExchangeRates WHERE IsDefault = 1) ER
LEFT JOIN (SELECT distinct DivisionID, UserID FROM UserDivisions WHERE UserID = @UserID ) UD
ON GLC.DivisionID  = UD.DivisionID
LEFT JOIN (SELECT  * FROM LinkLookup WHERE class = 'StockContainer') LLC
ON LLC.LinkLookupID = @FilterContainerID
LEFT JOIN (SELECT Top 1 * FROM AccTaxType WHERE IsDefault = 1) TT
ON TT.IsDefault = 1
LEFT JOIN (SELECT LookupID, upper(Value) as [Value]
FROM Lookup
where class like 'JournalType'
UNION ALL
SELECT -1, 'ACCOUNTS RECEIVABLE'
UNION ALL
SELECT -2, 'OUTPUT VAT CONTROL'
UNION ALL
SELECT -3, 'COST OF SALES'
UNION ALL
SELECT -4, 'INVENTORY'
UNION ALL
SELECT -5, 'INPUT VAT CONTROL'
UNION ALL
SELECT -6, 'BANK'
UNION ALL
SELECT -8, 'FOREIGN EXCHANGE'
UNION ALL
SELECT -9, 'ACCOUNTS PAYABLE'
UNION ALL
SELECT -10, 'UN-RECEIVED INVENTORY'
UNION ALL
SELECT -11, 'PREPAID EXPENSE'
UNION ALL
SELECT -12, 'CAPITAL'
UNION ALL
SELECT -13, 'INVENTORY ADJUSTMENT'
UNION ALL
SELECT -14, 'CAPITAL INPUT VAT CONTROL'
UNION ALL
SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
UNION ALL
SELECT -16, 'DISCOUNT ALLOWED'
UNION ALL
SELECT -17, 'DISCOUNT RECEIVED'  
UNION ALL
SELECT -18, 'OPENING BALANCE'
) LJ
ON GLC.GLCategoryID = LJ.LookupID
WHERE isnull( @FilterTangibleOnly ,0) = 0
AND (UD.DivisionID is not null OR GLC.DivisionID = 0)
AND (@FilterStockID = -GLC.GLCodeID OR isnull(@FilterStockID,0) = 0)
AND (LJ.Value collate database_default LIKE '%' + @FilterDescription + '%')
AND (isnull(@FilterStockTypeID,0) = 0)
AND (isnull(@FilterStockSubTypeID,0) = 0)
) A
ORDER BY A.[Description], A.[Code]
END
ELSE
BEGIN
SELECT distinct convert(varchar,A.StockID) + '#' + convert(varchar,A.ContainerID) + '#' + convert(varchar,A.[PriceCategoryID]) as [ID]   ,A.* FROM (
SELECT
LLC.LinkedTo as [DivisionID],
STK.StockID,
isnull(LLC.LinkLookupID, @FilterContainerID) as [ContainerID],
isnull(LPC.LookupID,@FilterPriceCategoryID ) as [PriceCategoryID],
TT.TaxTypeID,
isnull(SP.ExchangeRateID,ER.ExchangeRateID) as [ExchangeRateID],
SP.UseCostPlusMethod,
STK.StockCode as [Code],
STK.StockDescription as [Description],
LT.Value as [Type],
LST.Value as  [Sub Type],
LLC.Value as [Container],
LPC.Value as [Price Category],
TT.TaxTypeName as [Tax Type],
TT.TaxPercentage as [Tax Percent],
isnull(STK.SoldByToPurchasedByRatio,1)  as [Ratio],
SP.[BulkCostPriceEx] / STK.SoldByToPurchasedByRatio  as [Unit Cost Ex VAT],
SP.BulkCostPriceExForEx   as [Bulk Cost Ex VAT],
SP.SellingPriceEx as [Unit Price Ex VAT],
SP.SellingPriceEx * ((100 - ISNULL(ED.DiscountPercent, 0)) /100 ) as [Nett Price Ex VAT],
SP.MinSellingPriceEx as [Min Unit Price Ex VAT],
ED.DiscountFixed,
case when isnull(ED.DiscountFixed,0) <>0 and isnull(SP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / SP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END  as [Discount Percent],
isnull(QtyInContainer,0) as [Qty On Hand],
isnull(QtyOnSO,0) as [Qty On Sales Order],
isnull(QtyNeededForManufacture,0) as [Qty Needed For Manufacturing],
isnull(Available,0) as [Qty Available],
isnull(QtyBeingManufactured,0) as [Qty Being Manufactured],
isnull(QtyOnPO,0) as [Qty On Purchase Order],
isnull([NextPODate], 'None') as [Next Receive Date],
isnull([NextPOQty],0) * STK.SoldByToPurchasedByRatio as [Next Receive Qty]
FROM AccStock STK
CROSS JOIN (SELECT * FROM LinkLookup where class = 'StockContainer' AND( LinkLookupID = @FilterContainerID OR isnull(@FilterContainerID,0) = 0)) LLC
CROSS JOIN (SELECT * FROM Lookup where class = 'PriceCategory' AND (LookupID = @FilterPriceCategoryID OR isnull(@FilterPriceCategoryID ,0) = 0 )) LPC
CROSS JOIN (SELECT Top 1 * FROM ExchangeRates WHERE IsDefault = 1) ER
LEFT JOIN (SELECT * FROM @Restricted ) R
ON isnull(STK.StockType ,0) = R.StockTypeID
LEFT JOIN (SELECT distinct DivisionID, UserID FROM UserDivisions WHERE UserID = @UserID ) UD
ON LLC.LinkedTo = UD.DivisionID
LEFT JOIN (SELECT * FROM #Stock) S
ON STK.StockID = S.StockID
AND S.ContainerID = LLC.LinkLookupID
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @FilterEntityID ) E
ON E.EntityID = @FilterEntityID
LEFT JOIN AccTaxType TT
ON (isnull(STK.TaxTypeID,E.TaxTypeID) = TT.TaxTypeID OR (isnull(STK.TaxTypeID,isnull(E.TaxTypeID,0)) =0 AND TT.IsDefault = 1))
--Get all price lists
LEFT JOIN (SELECT Max (StockPriceID) as [StockPriceID], StockID, PriceCategoryID, DivisionID  FROM AccStockPrice WHERE GETDATE() BETWEEN ValidFrom AND ValidTo GROUP BY  StockID, PriceCategoryID, DivisionID ) SSP
ON STK.StockID = SSP.StockID AND LLC.LinkedTo = SSP.DivisionId AND LPC.LookupID = SSP.PriceCategoryID
LEFT JOIN ( SELECT StockPriceID,  StockId, CASE WHEN isnull(SP.IsForExDependant,0) = 1 THEN ForexBasePrice * ER.Rate  ELSE CostPriceEx END as [BulkCostPriceEx], CASE WHEN isnull(SP.IsForExDependant,0) = 1 THEN ForexBasePrice  ELSE CostPriceEx END as [BulkCostPriceExForEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], DivisionID, PriceCategoryID, UseCostPlusMethod, ER.ExchangeRateID
FROM AccStockPrice SP
LEFT JOIN ExchangeRates ER
ON (SP.ExchangeRateID = ER.ExchangeRateID AND isnull(SP.IsForExDependant,0) = 1)  ) SP
ON SSP.StockPriceID = SP.StockPriceId
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON STK.StockID = ED.StockID
LEFT JOIN ( SELECT CD.StockID, CM.DivisionID , Sum(CD.Qty) as [NextPOQty],Convert(varchar, min(isnull(CD.ETADate, CM.ETA))) as [NextPODate]
FROM CREDITOR_DETAIL CD
LEFT JOIN  CREDITOR_MASTER CM ON CD.DocID = CM.DocID
WHERE ETA >= @Date  AND DocType = 'Purchase Oder' AND DocStatus  = 'Completed'
GROUP BY CD.StockID, CM.DivisionID
) PO
ON STK.StockID = PO.StockID AND LLC.LinkedTo = PO.DivisionID
LEFT JOIN (SELECT * FROM Lookup where class = 'StockType') LT
ON STK.StockType = LT.LookupID
LEFT JOIN (SELECT * FROM Linklookup where class like 'StockSubType') LST
ON STK.SubTypeID = LST.LinkLookupID
WHERE isnull(STK.IsHidden ,0) = 0
AND UD.DivisionID is not null
AND ((@FilterAvailableOnly = 1 AND S.Available > 0) OR isnull(@FilterAvailableOnly,0) = 0)
AND ((@FilterTangibleOnly = 1 AND STK.IsTangible = 1) OR isnull( @FilterTangibleOnly ,0) = 0 )
AND (@FilterStockID = STK.StockID OR isnull(@FilterStockID,0) = 0)
AND (@FilterStockTypeID = STK.StockType OR isnull(@FilterStockTypeID,0) = 0)
AND (@FilterStockSubTypeID = STK.SubTypeID OR isnull(@FilterStockSubTypeID,0) = 0)
AND (STK.StockDescription LIKE '%' + @FilterDescription + '%' OR STK.StockCode LIKE '%' + @FilterDescription + '%' OR STK.StockDescription IS NULL)
AND R.Allowed = 1
AND STK.StockType IN (SELECT LookupID FROM Lookup where class = 'StockType' AND LookupID in ( SELECT LookupID FROM LookupUsers WHERE UserID=@UserID))


UNION ALL

SELECT  
LLC.LinkedTo as [DivisionID],
- GLC.GLCodeID,
isnull(LLC.LinkLookupID, 0 ) as [ContainerID] ,
isnull(@FilterPriceCategoryID ,0) as [PriceCategoryID],
TT.TaxTypeID,
ER.ExchangeRateID,
0 as [UseCostPlusMethod],
convert(varchar,GLC.GLCode) collate database_default as [Code],
LJ.Value collate database_default  as [Description],
GLC.GLType collate database_default  as [Type],
'' collate database_default  as [SubType],
isnull(LLC.Value,'None') collate database_default  as [Container],
'None' collate database_default  as [PriceCat],
TT.TaxTypeName as [Tax Type],
TT.TaxPercentage as [Tax Percent],
1 as [Ratio],
0 as [Unit Cost Ex VAT],
0 as [Bulk Cost Ex VAT],
0 as [Unit Price Ex VAT],
0 as [Nett Price Ex VAT],
0 as [Min Unit Price Ex VAT],
0 as [Discount Fixed],
0 as [Discount Percent],
0,0,0,0,0,0,'None', 0
FROM AccGLCode GLC
CROSS JOIN (SELECT Top 1 * FROM ExchangeRates WHERE IsDefault = 1) ER
LEFT JOIN (SELECT distinct DivisionID, UserID FROM UserDivisions WHERE UserID = @UserID ) UD
ON GLC.DivisionID  = UD.DivisionID
LEFT JOIN (SELECT  * FROM LinkLookup WHERE class = 'StockContainer') LLC
ON LLC.LinkLookupID = @FilterContainerID
LEFT JOIN (SELECT Top 1 * FROM AccTaxType WHERE IsDefault = 1) TT
ON TT.IsDefault = 1
LEFT JOIN (SELECT LookupID, upper(Value) as [Value]
FROM Lookup
where class like 'JournalType'
UNION ALL
SELECT -1, 'ACCOUNTS RECEIVABLE'
UNION ALL
SELECT -2, 'OUTPUT VAT CONTROL'
UNION ALL
SELECT -3, 'COST OF SALES'
UNION ALL
SELECT -4, 'INVENTORY'
UNION ALL
SELECT -5, 'INPUT VAT CONTROL'
UNION ALL
SELECT -6, 'BANK'
UNION ALL
SELECT -8, 'FOREIGN EXCHANGE'
UNION ALL
SELECT -9, 'ACCOUNTS PAYABLE'
UNION ALL
SELECT -10, 'UN-RECEIVED INVENTORY'
UNION ALL
SELECT -11, 'PREPAID EXPENSE'
UNION ALL
SELECT -12, 'CAPITAL'
UNION ALL
SELECT -13, 'INVENTORY ADJUSTMENT'
UNION ALL
SELECT -14, 'CAPITAL INPUT VAT CONTROL'
UNION ALL
SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'
UNION ALL
SELECT -16, 'DISCOUNT ALLOWED'
UNION ALL
SELECT -17, 'DISCOUNT RECEIVED'  
UNION ALL
SELECT -18, 'OPENING BALANCE'
) LJ
ON GLC.GLCategoryID = LJ.LookupID
WHERE isnull( @FilterTangibleOnly ,0) = 0
AND (UD.DivisionID is not null OR GLC.DivisionID = 0)
AND (@FilterStockID = -GLC.GLCodeID OR isnull(@FilterStockID,0) = 0)
AND (LJ.Value collate database_default LIKE '%' + @FilterDescription + '%')
AND (isnull(@FilterStockTypeID,0) = 0)
AND (isnull(@FilterStockSubTypeID,0) = 0)
AND IsNull(GLC.IsInActive,0)=0
) A
ORDER BY A.[Description], A.[Code]
end
SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO