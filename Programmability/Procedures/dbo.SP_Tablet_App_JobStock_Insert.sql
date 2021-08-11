SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE Procedure [dbo].[SP_Tablet_App_JobStock_Insert] (
@StockID INT,
@QTY Float,
@PriceCategoryID INT,
@PriceEx Float,
@ContainerID INT,
@ProjectID INT,
@UserID INT,
@LineID INT
)
AS
--Created By Freddy Schlechter 
--19/12/2018
---Last Modified By Dylan Auton
--20/12/2018 14:50:00

Declare @ReportCategorySetting INT
Set @ReportCategorySetting = (Select ISNULL(custValue,0) From CRMSetup Where Variable = 'DefaultReportCategory')



Insert Into Job_Stock (StockID,StockCode,StockDescription,Qty,PriceCategoryID,CostPriceEx,PriceEx,DiscPerc,TaxTypeID,Tax,MarkupPerc,ContainerId,ProjectId,DivisionId,DocID,ReportCategoryID)
Select Distinct
STK.StockID,
STK.StockCode,
STK.StockDescription,
@QTY,
CASE WHEN ISNULL(@PriceCategoryID,0) = 0 THEN NULL ELSE @PriceCategoryID END,
CASE WHEN ISNULL(@PriceCategoryID,0) = 0 THEN @PriceEx ELSE CASE WHEN ISNULL(ASP.CostPriceEx,0) = 0 THEN 1 ELSE ASP.CostPriceEx END END,
CASE WHEN ISNULL(@PriceCategoryID,0) = 0 THEN @PriceEx ELSE ASP.SellingPriceEx END,
0,
(Select Top 1 TaxTypeID From AccTaxType Where IsDefault = 1),
(Select Top 1 TaxPercentage From AccTaxType Where IsDefault = 1),
ASP.Markup,
@ContainerID,
@ProjectID,
P.DivID,
@ProjectID,
CASE @ReportCategorySetting WHEN 1 THEN	E.ReportCategoryID
							WHEN 2 THEN P.ProjectReportCategoryID
							WHEN 3 THEN LL.LinkedTo2
							WHEN 4 THEN STK.ReportCategoryID
							WHEN 5 THEN U.ReportCategoryID
							END
From Projects P 
Left Join AccStock STK
	ON STK.StockID = @StockID
Left Join Entity E
	ON P.EntityID = E.EntityID
Left Join AccStockPrice ASP
	ON ASP.StockId = @StockID AND ASP.PriceCategoryID = @PriceCategoryID
Left Join Users U
	ON U.UserID = @UserID
Left Join LinkLookup LL
	ON LL.LinkLookupID = @ContainerID
Where P.ProjectID = @ProjectID
	AND @LineID = 0
	
	
UPDATE JS SET
StockID = CASE WHEN ISNULL(@StockID,0) > 0 THEN STK.StockID ELSE JS.StockID END,
StockCode = CASE WHEN ISNULL(@StockID,0) > 0 THEN STK.StockCode ELSE JS.StockCode END,
StockDescription = CASE WHEN ISNULL(@StockID,0) > 0 THEN STK.StockDescription ELSE JS.StockDescription END, 
Qty = CASE WHEN ISNULL(@Qty,0) > 0 THEN @Qty ELSE JS.Qty END,
PriceCategoryID = CASE WHEN ISNULL(@PriceCategoryID,0) > 0 THEN @PriceCategoryID 
					   WHEN ISNULL(@PriceCategoryID,0) = 0 THEN NULL 
					   ELSE JS.PriceCategoryID END,
CostPriceEx = CASE WHEN ISNULL(@PriceCategoryID,0) = 0 THEN @PriceEx 
				ELSE CASE WHEN ISNULL(ASP.CostPriceEx,0) = 0 THEN 1 ELSE ASP.CostPriceEx END END,
PriceEx = CASE WHEN ISNULL(@PriceCategoryID,0) = 0 THEN @PriceEx ELSE ASP.SellingPriceEx END,
ContainerID = CASE WHEN @ContainerID > 0 THEN @ContainerID END
FROM
Job_Stock JS
LEFT JOIN Projects P
	ON P.ProjectID = JS.ProjectID
Left Join AccStock STK
	ON STK.StockID = @StockID
Left Join Entity E
	ON P.EntityID = E.EntityID
Left Join AccStockPrice ASP
	ON ASP.StockId = @StockID AND ASP.PriceCategoryID = @PriceCategoryID
Left Join Users U
	ON U.UserID = @UserID
Left Join LinkLookup LL
	ON LL.LinkLookupID = @ContainerID
WHERE JS.ProjectID = @ProjectID
		AND JS.LineID = @LineID
GO