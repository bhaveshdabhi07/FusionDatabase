SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Create_Quote_From_Job] (@ProjectID bigint, @CEDocID bigint)
AS


--Created by : Hal Fynn
--Created date : 2017/09/18 11:30
--Last modified : 2017/12/18 09:59

/*
DECLARE @ProjectID as Integer
DECLARE @CEDocID as Integer
SET @ProjectID = 414
SET @CEDocID = 76526
*/


INSERT INTO COST_ESTIMATE_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID,
CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, MarkupPerc,
WastePerc, Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
ReportCategoryID,AssetID, JobDepartmentID )

SELECT
@CEDocID,
StockID,
StockCode,
StockDescription,
Sum(Qty),
sum(splitQty),
SplitLength,
SplitWidth,
SplitHeight,
PriceCategoryID,
CostPrice,
SellingPrice,
DiscPerc,
TaxTypeID,
TaxPercentage,
Markup,
WastagePerc,
Comments,
ContainerID,
ComponentOfLineID,
max(Ranking) as [Ranking],
ProjectID,
DivisionID,
UseLandedCost,
HandlingFeePerc,
ReportCategoryID,
AssetID,
JobDepartmentID
FROM (
--Add items that need to be replaced (use customer's assigned price)
SELECT MM.StockID, MM.StockCode,StockDescription, MM.Qty, MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, isnull(E.PricelistID, SP.PriceCategoryID) as [PriceCategoryID],
isnull(SP.CostPriceEx,0) /isnull(SoldByToPurchasedbyRatio,1) as [CostPrice], isnull(SP.SellingPriceEx,0) as [SellingPrice], 0 as [DiscPerc], E.TaxTypeID, TT.TaxPercentage , isnull(SP.Markup,0) as [Markup] ,
MM.WastagePerc , 'New' as [Comments], isnull(MM.ToContainerID,MM.FromContainerID) as [ContainerID],
null as [ComponentOfLineID], MM.Ranking, M.ProjectID, M.DivisionID, 0 as [UseLandedCost],0 as [HandlingFeePerc],
null as [ReportCategoryID], null as [AssetID], null as [JobDepartmentID]
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN AccMANUFACTURE M
ON MM.DocID = M.DocID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
LEFT JOIN (SELECT StockId, DivisionID, PriceCategoryID, MAX(CostPriceEx) as [CostPriceEx], MAX(SellingPriceEx) as [SellingPriceEx], MAX(Markup) as [Markup]  FROM AccStockPrice WHERE Getdate() Between ValidFrom and Validto GROUP BY StockId, DivisionID, PriceCategoryID )  SP
ON MM.Stockid = SP.StockID AND M.DivisionID = SP.DivisionId AND ((SP.PriceCategoryID = E.PriceListID) OR (E.PriceListID is null and SP.PriceCategoryID = (SELECT max(LookupID) FROM Lookup where class = 'PriceCategory') ))
LEFT JOIN (SELECT StockID, SoldByToPurchasedbyRatio FROM  AccStock ) STK
ON MM.Stockid = STK.StockID
LEFT JOIN (SELECT * FROM AccTaxType ) TT
ON E.TaxTypeID = TT.TaxTypeID
WHERE M.ProjectID = @ProjectID
AND isnull(MM.Qty,0) <> 0

UNION ALL

--Add items that need to be repaired (use customer's assigned price only for labour)
SELECT  MM.StockID, MM.StockCode,StockDescription, MM.QtyForRepair, MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, isnull(E.PricelistID, SP.PriceCategoryID),
Case when isnull(Stk.IsTangible,0) = 0 THEN isnull(SP.CostPriceEx,0) /isnull(SoldByToPurchasedbyRatio,1) ELSE 0 END,
Case when isnull(Stk.IsTangible,0) = 0 THEN isnull(SP.SellingPriceEx,0) ELSE 0 END,
0 as [DiscPerc], E.TaxTypeID, TT.TaxPercentage ,
Case when isnull(Stk.IsTangible,0) = 0 THEN isnull(SP.Markup,0) ELSE 0 END,
MM.WastagePerc ,'Repair' as [Comments], isnull(MM.ToContainerID,MM.FromContainerID),
null as [ComponentOfLineID], MM.Ranking, M.ProjectID, M.DivisionID, 0 as [UseLandedCost],0 as [HandlingFeePerc],
null as [ReportCategoryID], null as [AssetID], null as [JobDepartmentID]
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN AccMANUFACTURE M
ON MM.DocID = M.DocID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
LEFT JOIN (SELECT top 0 * FROM AccStockPrice WHERE Getdate() Between ValidFrom and Validto )  SP
ON MM.Stockid = SP.StockID AND M.DivisionID = SP.DivisionId AND ((SP.PriceCategoryID = E.PriceListID) OR (E.PriceListID is null and SP.PriceCategoryID = (SELECT max(LookupID) FROM Lookup where class = 'PriceCategory') ))
LEFT JOIN (SELECT StockID, SoldByToPurchasedbyRatio, IsTangible  FROM  AccStock ) STK
ON MM.Stockid = STK.StockID
LEFT JOIN (SELECT * FROM AccTaxType ) TT
ON E.TaxTypeID = TT.TaxTypeID
WHERE M.ProjectID = @ProjectID
AND isnull(MM.QtyForRepair ,0) <> 0
AND isnull(MM.OriginalQty,0) <>0

UNION ALL


--Add items that need to be re-used
SELECT  MM.StockID, MM.StockCode,StockDescription, isnull(MM.OriginalQty,0)  - isnull(MM.QtyForRepair ,0)  - isnull(MM.Qty ,0), MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, isnull(E.PricelistID, SP.PriceCategoryID),
0, 0, 0 as [DiscPerc], E.TaxTypeID, TT.TaxPercentage , 0 ,
0 ,'Re-use' as [Comments], isnull(MM.ToContainerID,MM.FromContainerID),
null as [ComponentOfLineID], MM.Ranking, M.ProjectID, M.DivisionID, 0 as [UseLandedCost],0 as [HandlingFeePerc],
null as [ReportCategoryID], null as [AssetID], null as [JobDepartmentID]
FROM AccMANUFACTURE_MATERIALS MM
LEFT JOIN AccMANUFACTURE M
ON MM.DocID = M.DocID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
LEFT JOIN (SELECT top 0 * FROM AccStockPrice WHERE Getdate() Between ValidFrom and Validto )  SP
ON MM.Stockid = SP.StockID AND M.DivisionID = SP.DivisionId AND ((SP.PriceCategoryID = E.PriceListID) OR (E.PriceListID is null and SP.PriceCategoryID = (SELECT max(LookupID) FROM Lookup where class = 'PriceCategory') ))
LEFT JOIN (SELECT StockID, SoldByToPurchasedbyRatio FROM  AccStock ) STK
ON MM.Stockid = STK.StockID
LEFT JOIN (SELECT * FROM AccTaxType ) TT
ON E.TaxTypeID = TT.TaxTypeID
WHERE M.ProjectID = @ProjectID
AND isnull(MM.OriginalQty,0)  - isnull(MM.QtyForRepair ,0)  - isnull(MM.Qty ,0) > 0
) A
GROUP BY
StockID,
StockCode,
StockDescription,
SplitLength,
SplitWidth,
SplitHeight,
PriceCategoryID,
CostPrice,
SellingPrice,
DiscPerc,
TaxTypeID,
TaxPercentage,
Markup,
WastagePerc,
Comments,
ContainerID,
ComponentOfLineID,
ProjectID,
DivisionID,
UseLandedCost,
HandlingFeePerc,
ReportCategoryID,
AssetID,
JobDepartmentID
ORDER BY  Ranking, Stockcode





DECLARE @LastLineID as bigint
DECLARE @CurrentID as bigint

SET @CurrentID = (SELECT MIN(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0)
WHILE @CurrentID <=  (SELECT MAX(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0)
BEGIN
--Add regular Job Stock Items MAIN ITEMS
INSERT INTO COST_ESTIMATE_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID,
CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, MarkupPerc,
WastePerc, Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
ReportCategoryID,AssetID, JobDepartmentID)

SELECT Top 1 @CEDocID, MM.StockID, MM.StockCode,StockDescription, MM.Qty, MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, MM.PriceCategoryID  as [PriceCategoryID],
MM.CostPriceEx  as [CostPrice], MM.PriceEx  as [SellingPrice], MM.DiscPerc  as [DiscPerc], E.TaxTypeID, MM.Tax , isnull(MM.MarkupPerc ,0) as [Markup] ,
0 , MM.Comments  as [Comments], MM.ContainerID  as [ContainerID],
null as [ComponentOfLineID], MM.Rank, M.ProjectID, M.DivID, MM.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
MM.ReportCategoryID, MM.AssetID, MM.JobDepartmentID
FROM Job_Stock MM
LEFT JOIN Projects M
ON MM.DocID = M.ProjectID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
WHERE MM.DocID =@ProjectID
AND MM.LineID = @CurrentID  

SET @LastLineID =SCOPE_IDENTITY()

    
    --Add regular Job Stock Items COMPONENT ITEMS
INSERT INTO COST_ESTIMATE_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID,
CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, MarkupPerc,
WastePerc, Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
ReportCategoryID,AssetID, JobDepartmentID)

SELECT @CEDocID, MM.StockID, MM.StockCode,StockDescription, MM.Qty, MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, MM.PriceCategoryID  as [PriceCategoryID],
MM.CostPriceEx  as [CostPrice], MM.PriceEx  as [SellingPrice], MM.DiscPerc  as [DiscPerc], E.TaxTypeID, MM.Tax , isnull(MM.MarkupPerc ,0) as [Markup] ,
0 , MM.Comments  as [Comments], MM.ContainerID  as [ContainerID],
@LastLineID as [ComponentOfLineID], MM.Rank, M.ProjectID, M.DivID, MM.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
MM.ReportCategoryID, MM.AssetID, MM.JobDepartmentID
FROM Job_Stock MM
LEFT JOIN Projects M
ON MM.DocID = M.ProjectID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
WHERE MM.DocID =@ProjectID
AND ISNULL(MM.ComponentOfLineID,0) = @CurrentID
    

SET @CurrentID = (SELECT MIN(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 AND LineID > @CurrentID )
END
GO