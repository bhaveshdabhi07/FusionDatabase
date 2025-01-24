SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_INSERT_LINES] (@StockCode varchar(500),@EntityID int,@QTY float,@DocID bigint,@UserID int,@DocType varchar(100),@IsRental bit,@Duration int,@ReportCat varchar(500),@Container varchar(500), @GroupName varchar(max) = NULL, @PriceCategory varchar(120))
AS
-----------------------------------------------------
--Created By : Freddy Schlechter
--Created Date : 12/08/2020
--Modified By : JohanB
--Modified Date : 2022/09/09
--Comments : Added DivisionID to AccStockPrice joins
-----------------------------------------------------

--Test Params
--DECLARE @StockCode varchar(500) = 'LAB001'
--DECLARE @EntityID int = 799
--DECLARE @QTY float = 2
--DECLARE @DocID bigint = 11702
--DECLARE @UserID int = 1
--DECLARE @DocType varchar(100) = 'Quote' / 'SalesOrder' / 'PurchaseOrder'

DECLARE @StockID bigint = (Select Top 1 StockID From AccStock Where StockCode = @StockCode)
DECLARE @ContainerID int = (SELECT Top 1 LinkLookupID FROM LinkLookup WHERE Value LIKE @Container AND Class LIKE 'StockContainer')
DECLARE @ReportCatID int = (SELECT Top 1 LookupID FROM Lookup WHERE Value LIKE @ReportCat AND Class LIKE 'GLReportCategory')
DECLARE @PriceCategoryID nvarchar(max) = 0

IF(@PriceCategory = '')
	set @PriceCategoryID = (Select Top 1 PriceListID From Entity Where EntityID = @EntityID)
ELSE
	set @PriceCategoryID = (Select Max(LookupID) from Lookup where Class = 'pricecategory' and Value = @PriceCategory)


IF (@PriceCategoryID IS NULL)
	set @PriceCategoryID = (Select Top 1 PriceListID From Entity Where EntityID = @EntityID)


IF (@StockID IS NULL)
BEGIN
Select 'Stock Code ' + @StockCode + ' could not be found, please re-enter'
END

DECLARE @EntityDiscounts as Table
(
[StockID] bigint,
[DiscountPercent] float,
[DiscountFixed] float
)
IF isnull(@EntityID ,0) <> 0
BEGIN
INSERT INTO @EntityDiscounts
SELECT STK.StockID, max(DiscountPercent) as [DiscountPercent], max(DiscountFixed) as [DiscountFixed]
FROM AccEntityDiscount ED
LEFT JOIN (SELECT * FROM AccEntityDiscountPriceCategory WHERE (CharIndex(',' + convert(varchar, PriceCategoryID) + ',' ,  ',' + convert(varchar,@PriceCategoryID) + ',') > 0)) EDPC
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
where (ED.Entityid = @EntityID )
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

IF @DocType = 'SalesOrder'
BEGIN
Insert Into DEBTOR_DETAIL (DocID,StockID,StockCode,StockDescription,Qty,PriceCategoryID,CostPriceEx,PriceEx,DiscPerc,TaxTypeID,Tax,MarkupPerc,ContainerID,DivisionID)
Select Distinct
@DocID,
@StockID,
AST.StockCode,
AST.StockDescription,
@QTY,
E.PriceListID,
ASP.CostPriceEx,
ASP.SellingPriceEx,
ISNULL(case when isnull(ED.DiscountFixed,0) <>0 and isnull(ASP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / ASP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END,0),
(Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1),
(Select Top 1 TaxPercentage From AccTaxType Where IsDefault = 1),
ASP.Markup,
U.DefaultContainerID,
DM.DivisionID
From AccStock AST
Left Join Debtor_Master DM
ON DM.DocID = @DocID
Left Join AccStockPrice ASP
ON AST.StockID = ASP.StockId AND ASP.PriceCategoryID = @PriceCategoryID AND ASP.DivisionId = DM.DivisionID
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON AST.StockID = ED.StockID
Left Join Entity E
ON E.EntityID = @EntityID
Left Join USers U
ON U.USerID = @UserID
Where AST.StockID = @StockID
END


IF @DocType = 'PurchaseOrder'
BEGIN
Insert Into CREDITOR_DETAIL (DocID,StockID,StockCode,StockDescription,Qty,PriceCategoryID,CostPriceEx,PriceEx,DiscPerc,TaxTypeID,Tax,MarkupPerc,ContainerID,DivisionID)
Select Distinct
@DocID,
@StockID,
AST.StockCode,
AST.StockDescription,
@QTY,
E.PriceListID,
ASP.CostPriceEx,
ASP.SellingPriceEx,
ISNULL(case when isnull(ED.DiscountFixed,0) <>0 and isnull(ASP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / ASP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END,0),
(Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1),
(Select Top 1 TaxPercentage From AccTaxType Where IsDefault = 1),
ASP.Markup,
IsNull(@ContainerID, U.DefaultContainerID),
DM.DivisionID
From AccStock AST
Left Join CREDITOR_DETAIL DM
ON DM.DocID = @DocID
Left Join AccStockPrice ASP
ON AST.StockID = ASP.StockId AND ASP.PriceCategoryID = @PriceCategoryID AND ASP.DivisionId = DM.DivisionID
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON AST.StockID = ED.StockID
Left Join Entity E
ON E.EntityID = @EntityID
Left Join USers U
ON U.USerID = @UserID
Where AST.StockID = @StockID
END

IF @DocType = 'Quote'
BEGIN

IF @IsRental = 1
BEGIN
Insert Into COST_ESTIMATE_DETAIL(DocID,StockID,StockCode,StockDescription,Qty,PriceCategoryID,CostPriceEx,PriceEx,DiscPerc,TaxTypeID,Tax,MarkupPerc,ContainerID,DivisionID,ReportCategoryID, GroupName)
Select Distinct
@DocID,
@StockID,
AST.StockCode,
AST.StockDescription,
@QTY,
@PriceCategoryID,
ASP.CostPriceEx,
ASP.SellingPriceEx,
ISNULL(case when isnull(ED.DiscountFixed,0) <>0 and isnull(ASP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / ASP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END,0),
(Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1),
(Select Top 1 TaxPercentage From AccTaxType Where IsDefault = 1),
ASP.Markup,
@ContainerID,
DM.DivisionID,
@ReportCatID,
@GroupName
From AccStock AST
Left Join COST_ESTIMATE_MASTER DM
ON DM.DocID = @DocID
Left Join AccStockPrice ASP
ON AST.StockID = ASP.StockId AND ASP.PriceCategoryID = @PriceCategoryID AND ASP.DivisionId = DM.DivisionID
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON AST.StockID = ED.StockID
Left Join Entity E
ON E.EntityID = @EntityID
Left Join USers U
ON U.USerID = @UserID
Where AST.StockID = @StockID

DECLARE @CostLineID bigint = SCOPE_IDENTITY()

Insert Into Rental(DocType,DocID,LineID,QTY,Duration,RentalPeriodType,startDate,endDate,BaseCostPRiceEx,BasePriceEx)

SELECT
'Cost Estimate',
@DocID,
@CostLineID,
@QTY,
@Duration,
AST.RentalPeriodType,
DATEADD(day, DATEDIFF(day, 0, GETDATE()), '08:00:00'),
DATEADD(day, @Duration, DATEADD(day, DATEDIFF(day, 0, GETDATE()), '00:00:00')),
ASP.CostPriceEx,
ASP.SellingPriceEx
From AccStock AST
Left Join COST_ESTIMATE_MASTER DM
ON DM.DocID = @DocID
Left Join AccStockPrice ASP
ON AST.StockID = ASP.StockId AND ASP.PriceCategoryID = @PriceCategoryID AND ASP.DivisionId = DM.DivisionID
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON AST.StockID = ED.StockID
Left Join Entity E
ON E.EntityID = @EntityID
Left Join USers U
ON U.USerID = @UserID
Where AST.StockID = @StockID

DECLARE @RentalID bigint = SCOPE_IDENTITY()

UPDATE COST_ESTIMATE_DETAIL SET RentalLineID = @RentalID WHERE LineID = @CostLineID
UPDATE COST_ESTIMATE_DETAIL SET CostPriceEx = CostPriceEx * @Duration WHERE LineID = @CostLineID
UPDATE COST_ESTIMATE_DETAIL SET PriceEx = PriceEx * @Duration WHERE LineID = @CostLineID

DECLARE @RentComment varchar(500) = (SELECT CONVERT(varchar, ISNULL(CD.Qty,0)) + ' ' + (SELECT Top 1 ISNULL([Value],'') FROM AccSTOCK STK LEFT JOIN (SELECT Lookupid, Value FROM Lookup)L ON Stk.SoldBy =L.Lookupid WHERE STK.StockID = @StockID) + ', ' +
CONVERT(varchar,ISNULL(R.Duration,0)) + ' ' + ISNULL((SELECT Top 1 CASE RentalPeriodType WHEN 1 THEN 'Hours' WHEN 2 THEN 'Days' WHEN 3 THEN 'Weeks' WHEN 4 THEN 'Months' ELSE 'Unkown Period' END FROM AccSTOCK  WHERE StockID = @StockID),'') + ' @ ' + dbo.fnFormatNumber(ISNULL(PriceEx,0)) + ' each.'
FROM COST_ESTIMATE_DETAIL CD
LEFT JOIN Rental R
ON R.RentalID = CD.RentalLineID
WHERE CD.LineID = @CostLineID)

UPDATE COST_ESTIMATE_DETAIL SET Comments = @RentComment

END

IF @IsRental = 0
BEGIN
Insert Into COST_ESTIMATE_DETAIL(DocID,StockID,StockCode,StockDescription,Qty,PriceCategoryID,CostPriceEx,PriceEx,DiscPerc,TaxTypeID,Tax,MarkupPerc,ContainerID,DivisionID, GroupName)
Select Distinct
@DocID,
@StockID,
AST.StockCode,
AST.StockDescription,
@QTY,
E.PriceListID,
ASP.CostPriceEx,
ASP.SellingPriceEx,
ISNULL(case when isnull(ED.DiscountFixed,0) <>0 and isnull(ASP.SellingPriceEx,0) <> 0  THEN  (1.00 - (  ED.DiscountFixed / ASP.SellingPriceEx ))*100.00    ELSE ED.DiscountPercent END,0),
(Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1),
(Select Top 1 TaxPercentage From AccTaxType Where IsDefault = 1),
ASP.Markup,
U.DefaultContainerID,
DM.DivisionID,
@GroupName
From AccStock AST
Left Join COST_ESTIMATE_MASTER DM
ON DM.DocID = @DocID
Left Join AccStockPrice ASP
ON AST.StockID = ASP.StockId AND ASP.PriceCategoryID = @PriceCategoryID AND ASP.DivisionId = DM.DivisionID
LEFT JOIN (SELECT * FROM @EntityDiscounts) ED
ON AST.StockID = ED.StockID
Left Join Entity E
ON E.EntityID = @EntityID
Left Join USers U
ON U.USerID = @UserID
Where AST.StockID = @StockID
END
END
GO