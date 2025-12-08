SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Find]      
(      
@EntityID as int,      
@PriceCategoryID nvarchar(max) = null,      
@OnlyShowAvailable as bit,      
@OnlyShowSpecials as bit,      
@UserID as int,      
@StockCode as varchar(500) = null,      
@StockTypeID as nvarchar(max) = null,      
@IsSearch as bit,      
@StockIDs as nvarchar(max) = null,      
@Page as varchar(100) = null,      
@StockKeyword as varchar(500) = null,      
@IgnoreDiscounts as bit = 0,      
@start as int = null,      
@length as int = null,      
@IsB2C as bit = null,      
@ProductSubTypeID as int = null,      
@ProductSubSubTypeID as int = null,      
@ShowPromotional as bit = 0,      
@HideRecommended as bit = 0,      
@RecommendedTypeID as int = null,      
@RecommendedSubTypeID as int = null,      
@ShowRecommended as bit = 0,      
@SortType as int = null,    
@ShowUserFavourite as bit = 0,    
@IsEnterSearch as bit = 0,    
@ContainerIDs nvarchar(max) = NULL,    
@ShowTangible as bit = 0,    
@ProjectID as int = NULL,    
@IsEdit as bit = 0,    
@IsHideMachine as bit = 0    
)      
      
AS      
      
--Created by  : Hal Fynn      
--Created date  : 2017/12/04 16:45      
--Last modified by : Bhavesh Dabhi   
--Last modified date: 2025/12/08   
--Comments   : Added Supplier
      
SET NOCOUNT ON      
SET ANSI_WARNINGS OFF      
    
DECLARE @SupplierVatSettingValue varchar(10) = (Select SettingValue From SystemSetting Where SettingName = 'GET_VAT_FROM_SUPPLIER_LINKED_TO_JOB')    
DECLARE @SupplierVatSetting bit = (Select CASE WHEN @SupplierVatSettingValue = 'FALSE' THEN 0 ELSE 1 END)    
DECLARE @StockIDInt int = NULL    
    
IF (@SupplierVatSetting = 1 AND @ProjectID IS NOT NULL)    
BEGIN    
DECLARE @SupplierID int = (Select SupplierID From Projects Where ProjectID = @ProjectID)    
END    
    
IF (@SupplierID IS NOT NULL)    
BEGIN    
DECLARE @SupplierTaxType int= (Select TaxTypeID From Entity Where EntityID = @SupplierID)     
END    
    
IF (@SupplierTaxType IS NOT NULL)    
BEGIN    
DECLARE @SupplierTaxPerc decimal(18,2) = (Select Convert(decimal(18,2),TaxPercentage) From AccTaxType Where TaxTypeID = @SupplierTaxType)    
DECLARE @SupplierTaxName varchar(100) = (Select TaxTypeName From AccTaxType Where TaxTypeID = @SupplierTaxType)    
END    
    
IF OBJECT_ID('tempdb..#StockIDTable') IS NOT NULL DROP TABLE #StockIDTable      
    
SELECT value INTO #StockIDTable    
From STRING_SPLIT(@StockIDs, ',')    
Where RTRIM(value) <> ''    
    
IF ((Select COUNT(*) From #StockIDTable) = 1)    
BEGIN    
SET @StockIDInt = (Select Top 1 value from #StockIDTable)    
END    
    
     
DECLARE @Count bigint = CASE WHEN @IsSearch = 1 THEN 50 ELSE 9223372036854775807 END      
DECLARE @SpecialPriceCat  varchar(8000) = (SELECT Top 1 isnull(SettingValue,'') FROM SystemSetting WHERE SettingName = 'B2B_SPECIALS_SELECTION' )      
    
DECLARE @UserStockTypes VARCHAR(1000) = null    
DECLARE @UserStockSubTypes VARCHAR(1000) = null    
IF(ISNULL(@IsEdit,0) != 1)    
BEGIN    
 SET @UserStockTypes = (SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)      
 SET @UserStockSubTypes = (SELECT TOP 1 ISNULL(Productsubtypes,'') FROM USers WHERE UserID = @UserID)      
END    
    
    
IF OBJECT_ID('tempdb..#tblStockIDs') IS NOT NULL DROP TABLE #tblStockIDs      
CREATE TABLE #tblStockIDs    
(      
  StockID bigint      
)      
      
if(@StockCode is not null and @StockCode != '' AND ISNULL(@IsEnterSearch,0) = 0)      
Begin      
  Insert into #tblStockIDs      
  select StockID from AccStockKeyword sk where      
  sk.Keyword = @StockCode      
End      
      
      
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
    
IF OBJECT_ID('tempdb..#EntityDiscounts') IS NOT NULL DROP TABLE #EntityDiscounts      
    
----Get a temp table of applicable discounts      
CREATE TABLE #EntityDiscounts    
(      
[StockID] bigint,      
[DiscountPercent] float,      
[DiscountFixed] float      
)      
    
DECLARE @Date as varchar(20)      
SET @Date = CONVERT(varchar, getdate(),111) + ' 23:59:59'      
    
    
IF @Page <> 'POS'    
BEGIN    
--Get a temp table of available stock      
INSERT INTO #Stock      
EXEC SP_Stock_Availability @Date,0,1,1,1,0,'',@StockIDInt    
      
    
IF @IgnoreDiscounts = 0      
BEGIN      
INSERT INTO #EntityDiscounts      
SELECT distinct STK.StockID, max(DiscountPercent) as [DiscountPercent], max(DiscountFixed) as [DiscountFixed]      
FROM AccEntityDiscount ED      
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
where (ED.Entityid = @EntityID)      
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
      
--Get the final report      
      
SELECT * FROM      
(SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY      
CASE WHEN @SortType IS NULL THEN B.StockCode END,      
CASE WHEN @SortType = 1 THEN B.UnitPriceExVAT END desc,      
CASE WHEN @SortType = 2 THEN B.UnitPriceExVAT END,      
CASE WHEN @SortType = 3 THEN B.StockCode END,      
CASE WHEN @SortType = 4 THEN B.StockDescription END      
) as 'RowNumber', * FROM      
(      
SELECT distinct TOP (@count)      
 STK.StockID,      
 STK.StockCode,      
 STK.StockDescription,      
 SA.Available as [QtyAvailable],      
 SA.QtyInContainer,      
 isnull(ER.Currency,ERR.Currency) as [Currency],        
 ISNULL(@SupplierTaxType,isnull(TT.TaxTypeID,TTT.TaxTypeID)) as [TaxTypeID],      
 ISNULL(@SupplierTaxName,isnull(TT.TaxTypeName, TTT.TaxTypeName )) as [TaxTypeName] ,      
 ISNULL(@SupplierTaxPerc,isnull(TT.TaxPercentage ,TTT.TaxPercentage )) as [TaxPercent],      
 ((CASE WHEN ISNULL(SP.CostPriceExBuffer,0) > 0 THEN SP.CostPriceEx * ((ISNULL(SP.CostPriceExBuffer,0) + 100) / 100 ) ELSE SP.CostPriceEx END) / ISNULL(ER.Rate,ERR.Rate))  as [UnitCostExVAT],      
    
 CASE WHEN ISNULL(ED.DiscountFixed,0) <> 0 THEN    
  ED.DiscountFixed / ISNULL(ER.Rate,ERR.Rate)    
 ELSE    
  (SP.SellingPriceEx / ISNULL(ER.Rate,ERR.Rate))     
 END as [UnitPriceExVAT],      
 CASE WHEN ISNULL(ED.DiscountFixed,0) <> 0 THEN    
  ED.DiscountFixed / ISNULL(ER.Rate, ERR.Rate)    
 ELSE    
  ISNULL(ED.DiscountFixed, SP.SellingPriceEx / ISNULL(ER.Rate, ERR.Rate)) * ((100 - ISNULL(ED.DiscountPercent, 0)) /100 )     
 END as [UnitPriceExVATAfterDiscount],     
    
 (SP.MinSellingPriceEx / ISNULL(ER.Rate,ERR.Rate)) as [MinUnitPriceExVAT],      
 SP.NoDiscountAllowed,    
 ED.DiscountFixed,      
    
 CASE WHEN ISNULL(ED.DiscountFixed,0) <> 0 THEN    
  0.00    
 ELSE    
  (CASE WHEN ISNULL(ED.DiscountFixed,0) != 0 AND ISNULL(ED.DiscountPercent,0) = 0 AND (ISNULL(SP.SellingPriceEx,0) / ISNULL(ER.Rate,ERR.Rate)) != 0      
  THEN ((((ISNULL(ED.DiscountFixed,0) / (ISNULL(SP.SellingPriceEx,0) / ISNULL(ER.Rate,ERR.Rate))) * 100) - 100) * -1) ELSE ED.DiscountPercent END)     
 END as DiscountPercent,    
 STK.B2BTypeID,    
 STK.B2BSubTypeID,    
 STK.B2BSubSubTypeID,    
 STK.StockType as [StockTypeID],      
 LT.Value as [StockType],      
 STK.SubTypeID as [StockSubTypeID],      
 LLST.Value as [StockSubType],      
 STK.SubLinkLookupID as [StockSubSubTypeID],      
 LLLST.Value as [StockSubSubType],      
 STK.Specifications,      
 isnull(STK.[Length],0)/1000 as [Length(m)],      
 isnull(STK.[Width],0) /1000 as [Width(m)],      
 isnull(STK.[Height],0) /1000 as [Height(m)],      
 isnull(STK.[Weight],0) /1000 as [Weight(kg)],      
 STK.Additional1,      
 STK.Additional2,      
 STK.Additional3,      
 STK.Additional4,      
 STK.Additional5,      
 STK.Additional6,      
 LAdd5.value as [Additional5Name],      
 LAdd6.value as [Additional6Name] ,      
 STK.Additional7,      
 STK.Additional8,      
 STK.Additional9,      
 STK.Additional10,      
 LAdd9.value as [Additional9Name],      
 LAdd10.value as [Additional10Name],      
 STK.Additionaldate,      
 STK.StockImage,      
 LLC.LinkLookupID as [ContainerID],      
 LLC.Value as [Container],      
 LLC.LinkedTo as [DivisionID],      
 isnull(LPC.Value, 'No price') as [PriceCategory],      
 LPC.LookupID AS [PriceCategoryID],      
 LLC.LinkedTo2 as [ReportCategoryID],      
 (CASE WHEN ISNULL(STK.RequiresScanning,0) = 1 THEN 'True' ELSE 'False' END) as [RequiresScanning],      
 ISNULL(STK.IsManufactured,0) as [IsManufactured],      
 ISNULL(STK.IsTangible,0) as [IsTangible],      
 (CASE WHEN ESR.EntityStockRecommendID is null THEN CAST(0 as bit) ELSE CAST(1 as bit) END) as [isRecommended],      
 ISNULL(STK.IsRentable,0) as [IsRentable],      
 STK.quoteGroupID,    
 ISNULL(STK.IsHidden,0) as IsHidden,    
 (CASE WHEN usf.UserStockFavouriteID IS NULL THEN CAST(0 as bit) ELSE CAST(1 as bit) END) as isFavourite,    
 prby.Value as UOM,    
 STK.Extraspecifications,
 STK.EnableMultiplier,
Sup.SupplierID,
sup.SupplierName
FROM AccStock STK      
LEFT JOIN Lookup LT      
ON STK.StockType  = LT.LookupID      
LEFT JOIN LinkLookup LLST      
ON STK.SubTypeID = LLST.LinkLookupID      
LEFT JOIN SubLinkLookup LLLST      
ON STK.SubLinkLookupID = LLLST.SubLinkLookupID      
LEFT JOIN Lookup LAdd5      
ON STK.Additional5   = LAdd5.LookupID      
LEFT JOIN Lookup LAdd6      
ON STK.Additional6  =  LAdd6.LookupID      
LEFT JOIN Lookup LAdd9      
ON STK.Additional9  =  LAdd9.LookupID      
LEFT JOIN Lookup LAdd10      
ON STK.Additional10  =  LAdd10.LookupID      
left join Lookup prby    
on STK.PurchasedBy =prby.LookupID    
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @EntityID ) E      
ON E.EntityID = @EntityID      
LEFT JOIN AccTaxType TT      
ON E.TaxTypeID = TT.TaxTypeID      
LEFT JOIN AccTaxType TTT      
ON  TTT.IsDefault = 1      
LEFT JOIN ExchangeRates ER      
ON E.Currency = ER.ExchangeRateID      
LEFT JOIN ExchangeRates ERR      
ON ERR.IsDefault = 1 AND 1 = 1    
--Get the B2B or B2C or Sales Rep info:      
CROSS JOIN (SELECT top 1 UserID, Default_Customer, DefaultContainerID  FROM Users WHERE UserID = (CASE WHEN ISNULL(@IsEdit,0) = 1 THEN UserID ELSE @UserID END)) U      
--Get all containers that this user is allowed to see (based on division):      
CROSS JOIN (SELECT Distinct LinklookupID, LinkedTo, Value, LinkedTo2 FROM LinkLookup where class = 'StockContainer' and LinkedTo in (SELECT divisionid from UserDivisions where userID  = @UserID)) LLC      
--Get all containers that this user is allowed to see (based on user limitations):      
LEFT JOIN (SELECT * FROM UserContainers Where (@ContainerIDs IS NULL OR CharIndex(',' + convert(varchar,ContainerID ) +',' ,  ',' + @ContainerIDs + ',') > 0) ) UC      
ON U.UserID = UC.UserID AND LLC.LinkLookupID = UC.ContainerID      
--Get a count to see if this user is actually limited to any containers:      
LEFT JOIN (SELECT Count(UserContainerID) as [UserLimitedContainerCount] FROM UserContainers where UserID = (CASE WHEN ISNULL(@IsEdit,0) = 1 THEN UserID ELSE @UserID END)) UCC      
ON 1 = 1      
LEFT JOIN (SELECT StockID,ContainerID, Available,QtyInContainer  FROM #Stock ) SA      
ON STK.StockID = SA.StockID  AND LLC.LinkLookupID = SA.ContainerID     
--Get all price lists      
LEFT JOIN ( SELECT  StockId, CostPriceEx as [CostPriceEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], CostPriceExBuffer, DivisionID, PriceCategoryID,NoDiscountAllowed FROM AccStockPrice WHERE (ISNULL(NeverExpire,0)
  
 = 1 OR GETDATE() BETWEEN ValidFrom AND ValidTo)) SP      
ON STK.StockID = SP.StockID AND LLC.LinkedTo = SP.DivisionId      
LEFT JOIN (SELECT  LookupID, Value, CASE WHEN CharIndex( Lower(Ltrim(rtrim([Value]))),  isnull(@SpecialPriceCat,'')) > 0 THEN 1 ELSE 0 END as [IsSpecial] FROM Lookup WHERE Class ='PriceCategory') LPC      
ON SP.PriceCategoryID = LPC.LookupID      
LEFT JOIN (SELECT * FROM #EntityDiscounts) ED      
ON STK.StockID = ED.StockID      
LEFT JOIN EntityStockRecommended ESR      
ON STK.StockID = ESR.StockID AND ESR.EntityID = @EntityID AND ESR.ContainerID = UC.ContainerID      
LEFT JOIN UserStockFavourite usf      
ON STK.StockID = usf.StockID AND usf.UserID = @UserID    
LEFT JOIN AccStockContainer SCO    
ON SCO.StockID = STK.StockID    
AND SCO.ContainerID = LLC.LinkLookupID    
left join (select distinct StockId ,PriceCategoryID,E.EntityID as SupplierID,E.Company as SupplierName from AccStockPrice
  accSP  inner join Entity E on  E.EntityID = accSP.SupplierID where E.IsSupplier =1) Sup 
  on Sup.StockId= STK.StockID  and Sup.PriceCategoryID = SP.PriceCategoryID
WHERE      
(Isnull(@Page,'') = 'B2B' OR isnull(STK.IsHidden,0) = 0)      
AND ((ISNULL(STK.LimitToContainers,0) = 1 AND SCO.StockContainerID IS NOT NULL) OR ISNULL(STK.LimitToContainers,0) = 0)    
AND (@StockIDs is null OR CharIndex(',' + convert(varchar, STK.StockID) +',' ,  ',' + @StockIDs + ',') > 0)      
AND (@StockTypeID is null OR CharIndex(',' + convert(varchar, STK.B2BTypeID) +',' ,  ',' + @StockTypeID + ',') > 0 OR CharIndex(',' + convert(varchar, STK.StockType) +',' ,  ',' + @StockTypeID + ',') > 0)      
AND (@RecommendedTypeID is null OR ESR.TypeID  = @RecommendedTypeID)      
AND (@RecommendedSubTypeID is null OR ESR.SubTypeID  = @RecommendedSubTypeID)      
AND ((ISNULL(@ShowPromotional,0) = 1 AND ISNULL(STK.IsPromotional,0) = 1) OR ISNULL(@ShowPromotional,0) = 0)      
AND ((ISNULL(@HideRecommended,0) = 1 AND ESR.EntityStockRecommendID IS NULL) OR ISNULL(@HideRecommended,0) = 0)      
AND ((ISNULL(@ShowRecommended,0) = 1 AND ESR.EntityStockRecommendID IS NOT NULL) OR ISNULL(@ShowRecommended,0) = 0)      
AND ((ISNULL(@ShowUserFavourite,0) = 1 AND usf.UserStockFavouriteID IS NOT NULL) OR ISNULL(@ShowUserFavourite,0) = 0)    
AND ((ISNULL(@ShowTangible,0) = 1 AND ISNULL(stk.IsTangible,0) = 1) OR ISNULL(@ShowTangible,0) = 0)    
AND (ISNULL(@IsHideMachine,0) = 0 OR (ISNULL(@IsHideMachine,0) = 1 AND ISNULL(STK.IsMachine,0) != 1))    
AND (@ProductSubTypeID is null OR STK.B2BSubTypeID  = @ProductSubTypeID OR STK.SubTypeID  = @ProductSubTypeID)      
AND (@ProductSubSubTypeID is null OR STK.B2BSubSubTypeID  = @ProductSubSubTypeID OR STK.SubLinkLookupID  = @ProductSubSubTypeID)      
AND (isnull(@OnlyShowAvailable,0) = 0 OR ISNULL(stk.IsTangible,0) = 0 OR (isnull(@OnlyShowAvailable,0) = 1 AND isnull(SA.Available,0) > 0))      
AND ((isnull(UCC.UserLimitedContainerCount,0) = 0  OR UC.UserContainerID is not null))      
AND ( (ISNULL(@OnlyShowSpecials,0) = 0 AND ((CharIndex(',' + convert(varchar, SP.PriceCategoryID) + ',' ,  ',' + @PriceCategoryID + ',') > 0) OR SP.PriceCategoryID is null) )      
  OR      
  (ISNULL(@OnlyShowSpecials,0) = 1 AND LPC.IsSpecial = 1)      
)      
AND ((CharIndex(',' + convert(varchar, STK.B2BTypeID) + ',' ,  ',' + @UserStockTypes + ',') > 0 OR CharIndex(',' + convert(varchar, STK.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR ISNULL(@UserStockTypes,'') = '')      
AND ((CharIndex(',' + convert(varchar, STK.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR ISNULL(@UserStockSubTypes,'') = '')      
AND ((isnull(@Page,'') = 'B2B' AND (STK.showonB2B = 1 OR STK.ShowonB2C = 1)) OR (Isnull(@Page,'') <> 'B2B'))      
AND (ISNULL(@IsB2C,0) = 0 OR (@IsB2C = 1 AND STK.ShowOnB2C = 1))      
AND (@StockCode is null OR (ISNULL(@IsEnterSearch,0) = 0 AND (STK.StockCode LIKE '%'+@StockCode+'%' OR STK.StockDescription LIKE '%'+@StockCode+'%' OR      
STK.StockID IN (select DISTINCT StockID from #tblStockIDs) OR      
RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) = RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ','')))      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))) + ',%'      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE '%,' + RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))) + ',%'      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE '%,' + RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))))    
) OR    
(ISNULL(@IsEnterSearch,0) = 1 AND (STK.StockCode LIKE '%' + @StockCode + '%' OR STK.StockDescription LIKE '%' + @StockCode + '%')))      
) B      
) C      
WHERE      
(@Start is null OR RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1))      
      
END    
    
IF @Page = 'POS'    
BEGIN    
INSERT INTO #Stock    
    
Select    
distinct ST.STockID,    
(Select Top 1 LinkLookupID From LinkLookup where class = 'StockContainer'),    
NULL,    
(Select Top 1 Value From LinkLookup where class = 'StockContainer'),    
L.Value,    
LL.Value,    
ST.StockCode,    
ST.StockDescription,    
ST.Barcode,    
NULL,    
NULL,    
NULL,    
NULL,    
SL.Value,    
0,    
0,    
0,    
0,    
0,    
0,    
0,    
ST.LeadTime    
From AccStock ST    
Left Join Lookup L    
ON ST.StockType = L.LookupID    
Left Join LinkLookup LL    
ON ST.SubTypeID = LL.LinkLookupID    
Left Join Lookup SL    
ON ST.SoldBy = SL.LookupID    
    
    
    
IF @IgnoreDiscounts = 0      
BEGIN      
INSERT INTO #EntityDiscounts      
SELECT STK.StockID, min(DiscountPercent) as [DiscountPercent], min(DiscountFixed) as [DiscountFixed]      
FROM AccEntityDiscount ED      
LEFT JOIN (SELECT * FROM AccEntityDiscountPriceCategory WHERE (CharIndex(',' + convert(varchar, PriceCategoryID) + ',' ,  ',' + N'0,22016' + ',') > 0)) EDPC      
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
where (ED.Entityid = @EntityID)      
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
      
--Get the final report      
      
SELECT * FROM      
(SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY      
CASE WHEN @SortType IS NULL THEN B.StockCode END,      
CASE WHEN @SortType = 1 THEN B.UnitPriceExVAT END desc,      
CASE WHEN @SortType = 2 THEN B.UnitPriceExVAT END,      
CASE WHEN @SortType = 3 THEN B.StockCode END,      
CASE WHEN @SortType = 4 THEN B.StockDescription END      
) as 'RowNumber', * FROM      
(      
SELECT distinct TOP (@count)      
STK.StockID,      
STK.StockCode,      
STK.StockDescription,      
SA.Available as [QtyAvailable],      
SA.QtyInContainer,      
isnull(ER.Currency,ERR.Currency) as [Currency],        
ISNULL(@SupplierTaxType,isnull(TT.TaxTypeID,TTT.TaxTypeID)) as [TaxTypeID],      
ISNULL(@SupplierTaxName,isnull(TT.TaxTypeName, TTT.TaxTypeName )) as [TaxTypeName],      
ISNULL(@SupplierTaxPerc,isnull(TT.TaxPercentage ,TTT.TaxPercentage )) as [TaxPercent],      
((CASE WHEN ISNULL(SP.CostPriceExBuffer,0) > 0 THEN SP.CostPriceEx * ((ISNULL(SP.CostPriceExBuffer,0) + 100) / 100 ) ELSE SP.CostPriceEx END) / ISNULL(ER.Rate,ERR.Rate)) as [UnitCostExVAT],      
(SP.SellingPriceEx / ISNULL(ER.Rate,ERR.Rate)) as [UnitPriceExVAT],      
(SP.SellingPriceEx / ISNULL(ER.Rate,ERR.Rate)) * ((100 - ISNULL(ED.DiscountPercent, 0)) /100 ) as [UnitPriceExVATAfterDiscount],      
(SP.MinSellingPriceEx / ISNULL(ER.Rate,ERR.Rate)) as [MinUnitPriceExVAT],      
SP.NoDiscountAllowed,    
ED.DiscountFixed,      
(CASE WHEN ISNULL(ED.DiscountFixed,0) != 0 AND ISNULL(ED.DiscountPercent,0) = 0 AND (ISNULL(SP.SellingPriceEx,0) / ISNULL(ER.Rate,ERR.Rate)) != 0      
THEN ((((ISNULL(ED.DiscountFixed,0) / (ISNULL(SP.SellingPriceEx,0) / ISNULL(ER.Rate,ERR.Rate))) * 100) - 100) * -1) ELSE ED.DiscountPercent END) as DiscountPercent,      
STK.StockType as [StockTypeID],      
LT.Value as [StockType],      
STK.SubTypeID as [StockSubTypeID],      
LLST.Value as [StockSubType],      
STK.SubLinkLookupID as [StockSubSubTypeID],      
LLLST.Value as [StockSubSubType],      
STK.Specifications,      
isnull(STK.[Length],0)/1000 as [Length(m)],      
isnull(STK.[Width],0) /1000 as [Width(m)],      
isnull(STK.[Height],0) /1000 as [Height(m)],      
isnull(STK.[Weight],0) /1000 as [Weight(kg)],      
STK.Additional1,      
STK.Additional2,      
STK.Additional3,      
STK.Additional4,      
STK.Additional5,      
STK.Additional6,      
LAdd5.value as [Additional5Name],      
LAdd6.value as [Additional6Name] ,      
STK.Additional7,      
STK.Additional8,      
STK.Additional9,      
STK.Additional10,      
LAdd9.value as [Additional9Name],      
LAdd10.value as [Additional10Name],      
STK.Additionaldate,      
STK.StockImage,      
LLC.LinkLookupID as [ContainerID],      
LLC.Value as [Container],      
LLC.LinkedTo as [DivisionID],      
isnull(LPC.Value, 'No price') as [PriceCategory],      
LPC.LookupID AS [PriceCategoryID],      
LLC.LinkedTo2 as [ReportCategoryID],      
(CASE WHEN ISNULL(STK.RequiresScanning,0) = 1 THEN 'True' ELSE 'False' END) as [RequiresScanning],      
ISNULL(STK.IsManufactured,0) as [IsManufactured],      
ISNULL(STK.IsTangible,0) as [IsTangible],      
(CASE WHEN ESR.EntityStockRecommendID is null THEN CAST(0 as bit) ELSE CAST(1 as bit) END) as [isRecommended],      
ISNULL(STK.IsRentable,0) as [IsRentable],      
STK.quoteGroupID,    
ISNULL(STK.IsHidden,0) as IsHidden,    
(CASE WHEN usf.UserStockFavouriteID IS NULL THEN CAST(0 as bit) ELSE CAST(1 as bit) END) as isFavourite,    
prby.Value as UOM,    
STK.Extraspecifications,
STK.EnableMultiplier,
ISNULL(STK.RequiresBatchNo,0) as [RequiresBatchNo],
STK.Barcode,
Sup.SupplierID,
sup.SupplierName
FROM AccStock STK      
LEFT JOIN Lookup LT      
ON STK.StockType  = LT.LookupID      
LEFT JOIN LinkLookup LLST      
ON STK.SubTypeID = LLST.LinkLookupID      
LEFT JOIN SubLinkLookup LLLST      
ON STK.SubLinkLookupID = LLLST.SubLinkLookupID      
LEFT JOIN Lookup LAdd5      
ON STK.Additional5   = LAdd5.LookupID      
LEFT JOIN Lookup LAdd6      
ON STK.Additional6  =  LAdd6.LookupID      
LEFT JOIN Lookup LAdd9      
ON STK.Additional9  =  LAdd9.LookupID      
LEFT JOIN Lookup LAdd10      
ON STK.Additional10  =  LAdd10.LookupID        
left join Lookup prby    
on STK.PurchasedBy =prby.LookupID    
LEFT JOIN (SELECT Top 1 EntityID, TaxTypeID,Currency, CreditLimit, PriceListID  FROM Entity WHERE EntityID = @EntityID ) E      
ON E.EntityID = @EntityID      
LEFT JOIN AccTaxType TT      
ON E.TaxTypeID = TT.TaxTypeID      
LEFT JOIN AccTaxType TTT      
ON  TTT.IsDefault = 1      
LEFT JOIN ExchangeRates ER      ON E.Currency = ER.ExchangeRateID    
  LEFT JOIN ExchangeRates ERR      
ON ERR.IsDefault = 1 AND 1 = 1    
--Get the B2B or B2C or Sales Rep info:      
CROSS JOIN (SELECT top 1 UserID, Default_Customer, DefaultContainerID  FROM Users WHERE UserID = (CASE WHEN ISNULL(@IsEdit,0) = 1 THEN UserID ELSE @UserID END)) U      
--Get all containers that this user is allowed to see (based on division):      
CROSS JOIN (SELECT Distinct LinklookupID, LinkedTo, Value, LinkedTo2 FROM LinkLookup where class = 'StockContainer' and LinkedTo in (SELECT divisionid from UserDivisions where userID  = @UserID)) LLC      
--Get all containers that this user is allowed to see (based on user limitations):      
LEFT JOIN (SELECT * FROM UserContainers Where (@ContainerIDs IS NULL OR CharIndex(',' + convert(varchar,ContainerID ) +',' ,  ',' + @ContainerIDs + ',') > 0) ) UC      
ON U.UserID = UC.UserID AND LLC.LinkLookupID = UC.ContainerID      
--Get a count to see if this user is actually limited to any containers:      
LEFT JOIN (SELECT Count(UserContainerID) as [UserLimitedContainerCount] FROM UserContainers where UserID = (CASE WHEN ISNULL(@IsEdit,0) = 1 THEN UserID ELSE @UserID END)) UCC      
ON 1 = 1      
LEFT JOIN (SELECT StockID,ContainerID, Available,QtyInContainer  FROM #Stock ) SA      
ON STK.StockID = SA.StockID  AND LLC.LinkLookupID = SA.ContainerID      
--Get all price lists      
LEFT JOIN ( SELECT  StockId, CostPriceEx as [CostPriceEx], (SellingPriceEx) as [SellingPriceEx], (MinSellingPriceEx ) as [MinSellingPriceEx], CostPriceExBuffer, DivisionID, PriceCategoryID,NoDiscountAllowed FROM AccStockPrice WHERE (ISNULL(NeverExpire,0) 
  
= 1 OR GETDATE() BETWEEN ValidFrom AND ValidTo)) SP      
ON STK.StockID = SP.StockID AND LLC.LinkedTo = SP.DivisionId      
LEFT JOIN (SELECT  LookupID, Value, CASE WHEN CharIndex( Lower(Ltrim(rtrim([Value]))),  isnull(@SpecialPriceCat,'')) > 0 THEN 1 ELSE 0 END as [IsSpecial] FROM Lookup WHERE Class ='PriceCategory') LPC      
ON SP.PriceCategoryID = LPC.LookupID      
LEFT JOIN (SELECT * FROM #EntityDiscounts) ED      
ON STK.StockID = ED.StockID      
LEFT JOIN EntityStockRecommended ESR      
ON STK.StockID = ESR.StockID AND ESR.EntityID = @EntityID AND ESR.ContainerID = UC.ContainerID      
LEFT JOIN UserStockFavourite usf      
ON STK.StockID = usf.StockID AND usf.UserID = @UserID    
LEFT JOIN AccStockContainer SCO    
ON SCO.StockID = STK.StockID    
AND SCO.ContainerID = LLC.LinkLookupID   
left join (select distinct StockId ,PriceCategoryID,E.EntityID as SupplierID,E.Company as SupplierName from AccStockPrice
  accSP  inner join Entity E on  E.EntityID = accSP.SupplierID where E.IsSupplier =1) Sup 
  on Sup.StockId= STK.StockID  and Sup.PriceCategoryID = SP.PriceCategoryID
WHERE      
(Isnull(@Page,'') = 'B2B' OR isnull(STK.IsHidden,0) = 0)      
AND ((ISNULL(STK.LimitToContainers,0) = 1 AND SCO.StockContainerID IS NOT NULL) OR ISNULL(STK.LimitToContainers,0) = 0)    
AND (@StockIDs is null OR CharIndex(',' + convert(varchar, STK.StockID) +',' ,  ',' + @StockIDs + ',') > 0)      
AND (@StockTypeID is null OR CharIndex(',' + convert(varchar, STK.B2BTypeID) +',' ,  ',' + @StockTypeID + ',') > 0 OR CharIndex(',' + convert(varchar, STK.StockType) +',' ,  ',' + @StockTypeID + ',') > 0)      
AND (@RecommendedTypeID is null OR ESR.TypeID  = @RecommendedTypeID)      
AND (@RecommendedSubTypeID is null OR ESR.SubTypeID  = @RecommendedSubTypeID)      
AND ((ISNULL(@ShowPromotional,0) = 1 AND ISNULL(STK.IsPromotional,0) = 1) OR ISNULL(@ShowPromotional,0) = 0)      
AND ((ISNULL(@HideRecommended,0) = 1 AND ESR.EntityStockRecommendID IS NULL) OR ISNULL(@HideRecommended,0) = 0)      
AND ((ISNULL(@ShowRecommended,0) = 1 AND ESR.EntityStockRecommendID IS NOT NULL) OR ISNULL(@ShowRecommended,0) = 0)      
AND ((ISNULL(@ShowUserFavourite,0) = 1 AND usf.UserStockFavouriteID IS NOT NULL) OR ISNULL(@ShowUserFavourite,0) = 0)    
AND (ISNULL(@IsHideMachine,0) = 0 OR (@IsHideMachine = 1 AND ISNULL(STK.IsMachine,0) != 1))    
AND (@ProductSubTypeID is null OR STK.B2BSubTypeID  = @ProductSubTypeID OR STK.SubTypeID  = @ProductSubTypeID)      
AND (@ProductSubSubTypeID is null OR STK.B2BSubSubTypeID  = @ProductSubSubTypeID OR STK.SubLinkLookupID  = @ProductSubSubTypeID)      
AND (isnull(@OnlyShowAvailable,0) = 0 OR ISNULL(stk.IsTangible,0) = 0 OR (isnull(@OnlyShowAvailable,0) = 1 AND isnull(SA.Available,0) > 0))      
AND ((isnull(UCC.UserLimitedContainerCount,0) = 0  OR UC.UserContainerID is not null))      
AND ( (ISNULL(@OnlyShowSpecials,0) = 0 AND ((CharIndex(',' + convert(varchar, SP.PriceCategoryID) + ',' ,  ',' + @PriceCategoryID + ',') > 0) OR SP.PriceCategoryID is null) )      
  OR      
  (ISNULL(@OnlyShowSpecials,0) = 1 AND LPC.IsSpecial = 1)      
)      
AND ((CharIndex(',' + convert(varchar, STK.B2BTypeID) + ',' ,  ',' + @UserStockTypes + ',') > 0 OR CharIndex(',' + convert(varchar, STK.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR ISNULL(@UserStockTypes,'') = '')      
AND ((CharIndex(',' + convert(varchar, STK.StockID) + ',' ,  ',' + @UserStockSubTypes + ',') > 0) OR ISNULL(@UserStockSubTypes,'') = '')      
AND ((isnull(@Page,'') = 'B2B' AND (STK.showonB2B = 1 OR STK.ShowonB2C = 1)) OR (Isnull(@Page,'') <> 'B2B'))      
AND (@IsB2C IS NULL OR @IsB2C = 0 OR (@IsB2C = 1 AND STK.ShowOnB2C = 1))      
AND (@StockCode is null OR (ISNULL(@IsEnterSearch,0) = 0 AND (STK.StockCode LIKE '%'+@StockCode+'%' OR STK.StockDescription LIKE '%'+@StockCode+'%' OR      
STK.StockID IN (select DISTINCT StockID from #tblStockIDs) OR  STK.Barcode LIKE '%'+@StockCode+'%' OR    
RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) = RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ','')))      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))) + ',%'      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE '%,' + RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))) + ',%'      
OR RTRIM(LTRIM(REPLACE(LOWER(STK.Extraspecifications),' ',''))) LIKE '%,' + RTRIM(LTRIM(REPLACE(LOWER(@StockCode),' ',''))))    
) OR    
(ISNULL(@IsEnterSearch,0) = 1 AND STK.StockCode = @StockCode))      
) B      
) C      
WHERE      
(@Start is null OR RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1))      
END    
SET NOCOUNT OFF      
SET ANSI_WARNINGS ON
GO