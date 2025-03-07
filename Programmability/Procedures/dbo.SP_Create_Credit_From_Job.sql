SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Create_Credit_From_Job] (@ProjectID bigint, @CMDocID bigint, @LineIDs varchar(8000), @JobLineIDs varchar(8000))
AS


--Created by		:	Johan Beukes
--Created date		:	2017/09/22 08:30
--Last modified by	:	Johan Beukes
--Last modified		:	2025/02/05 16:22

/*
DECLARE @ProjectID as Integer
DECLARE @CMDocID as Integer
DECLARE @LineIDs as varchar(8000)
SET @ProjectID = 698
SET @CMDocID = 319530
SET @LineIDs = '0'
*/


DECLARE @LastLineID as bigint
DECLARE @CurrentID as bigint
DECLARE @EntityID as int
DECLARE @PriceCategoryID as int

SET @Entityid = (SELECT Top 1 EntityID FROM CREDITOR_MASTER  where DocID = @CMDocID )
SET @PriceCategoryID = (SELECT Top 1 PricelistID  FROM Entity where EntityID = @EntityID)


SET @CurrentID = (SELECT MIN(LineID) FROM AccMANUFACTURE_MATERIALS MM LEFT JOIN AccMANUFACTURE M ON MM.DocID = M.DocID WHERE M.ProjectID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 /*and ISNULL(ComponentOfLineID,0) in (SELECT LineID FROM AccMANUFACTURE_MATERIALS where ISNULL(ComponentOfLineID,0) = 0)*/ AND RepairsCompleted = 1  and SupplierCreditNoteLineID is null AND (@LineIDs ='0' OR CharIndex( ',' + convert(varchar,MM.ComponentOfLineID) +',' ,  ',' + @LineIDs + ',') > 0)  )
WHILE @CurrentID <=  (SELECT MAX(LineID) FROM AccMANUFACTURE_MATERIALS  MM LEFT JOIN AccMANUFACTURE M ON MM.DocID = M.DocID  WHERE M.ProjectID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 /*and   ISNULL(ComponentOfLineID,0) in (SELECT LineID FROM AccMANUFACTURE_MATERIALS where ISNULL(ComponentOfLineID,0) = 0)*/  AND RepairsCompleted = 1 AND SupplierCreditNoteLineID is null AND (@LineIDs ='0' OR CharIndex( ',' + convert(varchar,MM.ComponentOfLineID) +',' ,  ',' + @LineIDs + ',') > 0)  )
BEGIN
			--Add Repair & Manufacturing Job Stock Items MAIN ITEMS
			INSERT INTO CREDITOR_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID, 
			CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax,
			Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
			ReportCategoryID,AssetID, JobDepartmentID, SerialNumber, GroupName ) 

			SELECT Top 1 @CMDocID, MM.StockID, MM.StockCode,StockDescription, CASE WHEN MM.Qty = 0 THEN MM.OriginalQty ELSE MM.Qty END  / STK.SoldByToPurchasedByRatio as [Qty], MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, E.PriceListID  as [PriceCategoryID], 
			SP.CostPriceEx as [CostPrice], 
			SP.CostPriceEx  as [SellingPrice], 
			ED.DiscountPercent as [DiscPerc], E.TaxTypeID, TT.TaxPercentage , 
			rtrim(isnull('T/N:' + Sc.SerialNumber,'') + isnull(' - S/N:'  + MM.Comments,''))   as [Comments], isnull(MM.ToContainerID, MM.FromContainerID)   as [ContainerID], 
			null as [ComponentOfLineID], MM.LineID as [Rank], M.ProjectID, P.DivID, SP.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
			isnull(LLC.LinkedTo2, P.ProjectReportCategoryID), null as [AssetID], P.JobDepartmentID, Sc.SerialNumber, StockDescription as [GroupName]
			FROM AccMANUFACTURE_MATERIALS MM
			LEFT JOIN LinkLookup LLC
			ON  isnull(MM.ToContainerID, MM.FromContainerID) = LLC.LinkLookupID 
			LEFT JOIN AccMANUFACTURE M
			ON MM.DocID = M.DocID 
			LEFT JOIN (SELECT MAX(SerialNumber) as [SerialNumber], UnitPurchasePriceEx as [UnitPurchasePriceEx], LineID FROM AccStockControl WHERE DocType = 'Manufacturing' Group By LineID,UnitPurchasePriceEx ) SC 
			ON MM.LineID = SC.LineID 
			LEFT JOIN (SELECT * FROM Projects) P
			ON M.ProjectID = P.ProjectID
			LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID , Company FROM Entity) E
			ON M.Entityid = E.Entityid
			LEFT JOIN (SELECT Stockid, SoldByToPurchasedByRatio  from AccStock) STK
			ON MM.Stockid= STK.Stockid 
			LEFT JOIN (SELECT * FROM AccStockPrice where GETDATE() between ValidFrom and ValidTo ) SP
			ON P.DivID = SP.DivisionId AND E.PriceListID = SP.PriceCategoryID  AND MM.StockID = SP.StockId 
			LEFT JOIN AccTaxType TT
			ON E.TaxTypeID = TT.TaxTypeID 
			LEFT JOIN (	SELECT STK.StockID, max(DiscountPercent) as [DiscountPercent], max(DiscountFixed) as [DiscountFixed]
					FROM AccEntityDiscount ED
					LEFT JOIN (SELECT * FROM AccEntityDiscountStock) EDS
						ON ED.EntityDiscountID = EDS.EntityDiscountID
					LEFT JOIN (SELECT StockID, StockType, SubTypeID  FROM AccStock) STK
						ON EDS.StockID =STK.StockID OR EDS.StockID = 0
					LEFT JOIN (SELECT * FROM AccEntityDiscountPriceCategory WHERE PriceCategoryID IN (0, @PriceCategoryID )) EDPC
						ON ED.EntityDiscountID = EDPC.EntityDiscountID
					LEFT JOIN (SELECT * FROM AccEntityDiscountStockType) EDST
						ON ED.EntityDiscountID = EDST.EntityDiscountID AND (EDST.StockTypeID = STK.StockType OR EDST.StockTypeID = 0)
					LEFT JOIN (SELECT * FROM AccEntityDiscountStockSubType ) EDSST
						ON ED.EntityDiscountID = EDSST.EntityDiscountID AND (EDSST.StockSubTypeID = STK.SubTypeID OR EDSST.StockSubTypeID = 0)
					where (ED.Entityid = @EntityID OR ED.EntityID = 0)
					AND EDS.StockID is not null
					AND EDPC.PriceCategoryID is not null
					AND EDST.StockTypeID is not null
					AND EDSST.StockSubTypeID is not null
					AND GetDate() between ED.ValidFrom AND ED.ValidTo
					AND (isnull(DiscountPercent,0) > 0 OR isnull(discountFixed,0) > 0  )
					AND ((isnull(ED.MinQty,0) <= 1 AND isnull(ED.BreakPointType,1) = 1) OR (isnull(ED.MinAmt,0) <= 0 AND isnull(ED.BreakPointType,1) = 2))
					GROUP BY STK.StockID) ED
				ON MM.StockID = ED.StockID OR ED.StockID = 0
			WHERE MM.LineID = @CurrentID  

			SET @LastLineID =SCOPE_IDENTITY()
			UPDATE AccMANUFACTURE_MATERIALS SET SupplierCreditNoteLineID = @LastLineID WHERE LineID  =@CurrentID

			    
				--Add Repair & Manufacturing Job Stock Items COMPONENT ITEMS
			INSERT INTO CREDITOR_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID, 
			CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, 
			Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
			ReportCategoryID,AssetID, JobDepartmentID, SerialNumber ) 

			SELECT @CMDocID, MM.StockID, MM.StockCode,StockDescription, MM.Qty / STK.SoldByToPurchasedByRatio , MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, E.PriceListID   as [PriceCategoryID], 
			SP.CostPriceEx   as [CostPrice], SP.CostPriceEx    as [SellingPrice], 0  as [DiscPerc], E.TaxTypeID, TT.TaxPercentage  ,
			rtrim(isnull(Sc.SerialNumber,'')  + isnull(' - ' + MM.Comments,''))    as [Comments], isnull(MM.FromContainerID, MM.ToContainerID )  as [ContainerID], 
			/*@LastLineID*/ null as [ComponentOfLineID], MM.lineid as [Rank], M.ProjectID, P.DivID, SP.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
			isnull(LLC.LinkedTo2, P.ProjectReportCategoryID) , null as [AssetID], P.JobDepartmentID, SC.SerialNumber  
			FROM AccMANUFACTURE_MATERIALS MM
			LEFT JOIN LinkLookup LLC
			ON isnull(MM.FromContainerID, MM.ToContainerID )  = LLC.LinkLookupID 
			LEFT JOIN AccMANUFACTURE M
			ON MM.DocID = M.DocID 
			LEFT JOIN (SELECT MAX(SerialNumber) as [SerialNumber], LineID,  StockControlID FROM AccStockControl WHERE DocType = 'Manufacturing' Group By LineID,StockControlID ) SC 
			ON MM.LineID = SC.LineID 
			LEFT JOIN (SELECT   StockControlID, CalculatedUnitCost FROM AccStockControlValuation ) SCV
			ON SC.StockControlID = SCV.StockControlID
			LEFT JOIN (SELECT * FROM Projects) P
			ON M.ProjectID = P.ProjectID
			LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
			ON M.Entityid = E.Entityid
			LEFT JOIN (SELECT Stockid, SoldByToPurchasedByRatio  from AccStock) STK
			ON MM.Stockid= STK.Stockid 
			LEFT JOIN (SELECT * FROM AccStockPrice where GETDATE() between ValidFrom and ValidTo ) SP
			ON P.DivID = SP.DivisionId AND E.PriceListID = SP.PriceCategoryID  AND MM.StockID = SP.StockId 
			LEFT JOIN (SELECT LineID, ComponentOfLineID FROM AccMANUFACTURE_MATERIALS) Rt
			ON MM.ComponentOfLineID = RT.LineID 
			LEFT JOIN AccTaxType TT
			ON E.TaxTypeID = TT.TaxTypeID 
			WHERE  (ISNULL(MM.ComponentOfLineID,0) = @CurrentID OR ISNULL(Rt.ComponentOfLineID,0) = @CurrentID  )
			AND isnull(MM.Qty,0) <> 0
			    

			SET @CurrentID = (SELECT MIN(LineID) FROM AccMANUFACTURE_MATERIALS MM LEFT JOIN AccMANUFACTURE M ON MM.DocID = M.DocID WHERE M.ProjectID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 /*and ISNULL(ComponentOfLineID,0)  in (SELECT LineID FROM AccMANUFACTURE_MATERIALS where ISNULL(ComponentOfLineID,0) = 0)*/ AND LineID > @CurrentID  AND RepairsCompleted = 1  and SupplierCreditNoteLineID is null AND (@LineIDs ='0' OR CharIndex( ',' + convert(varchar,MM.ComponentOfLineID) +',' ,  ',' + @LineIDs + ',') > 0)  )
END 



SET @CurrentID = (SELECT MIN(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 AND (@JobLineIDs ='0' OR CharIndex( ',' + convert(varchar,LineID) +',' ,  ',' + @JobLineIDs + ',') > 0))
WHILE @CurrentID <=  (SELECT MAX(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 AND (@JobLineIDs ='0' OR CharIndex( ',' + convert(varchar,LineID) +',' ,  ',' + @JobLineIDs + ',') > 0))
BEGIN
--Add regular Job Stock Items MAIN ITEMS
INSERT INTO CREDITOR_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID, 
CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, 
Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
ReportCategoryID,AssetID, JobDepartmentID) 

SELECT Top 1 @CMDocID, MM.StockID, MM.StockCode,StockDescription, MM.Qty / isnull(STK.SoldByToPurchasedByRatio,1) , MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, MM.PriceCategoryID  as [PriceCategoryID], 
MM.CostPriceEx  as [CostPrice], MM.CostPriceEx   as [SellingPrice], MM.DiscPerc  as [DiscPerc], E.TaxTypeID, MM.Tax ,
MM.Comments  as [Comments], MM.ContainerID  as [ContainerID], 
null as [ComponentOfLineID], MM.Rank, M.ProjectID, M.DivID, MM.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
MM.ReportCategoryID, null as [AssetID], MM.JobDepartmentID
FROM Job_Stock MM
LEFT JOIN Projects M 
ON MM.DocID = M.ProjectID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
LEFT JOIN (SELECT StockID, SoldbytoPurchasedByRatio FROM AccStock) STK
ON MM.StockID = STK.StockID 
WHERE MM.DocID =@ProjectID
AND MM.LineID = @CurrentID  

SET @LastLineID =SCOPE_IDENTITY()

    
--Add regular Job Stock Items COMPONENT ITEMS
INSERT INTO CREDITOR_DETAIL (DocId, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth,SplitHeight, PriceCategoryID, 
CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, 
Comments, ContainerId, ComponentOfLineID, Rank, ProjectID, DivisionID, UseLandedCost,HandlingFeePerc,
ReportCategoryID,AssetID, JobDepartmentID) 

SELECT @CMDocID, MM.StockID, MM.StockCode,StockDescription, MM.Qty / ISNULL(STK.SoldByToPurchasedByRatio,1), MM.splitQty, MM.SplitLength, MM.SplitWidth, MM.SplitHeight, MM.PriceCategoryID  as [PriceCategoryID], 
MM.CostPriceEx  as [CostPrice], MM.CostPriceEx   as [SellingPrice], MM.DiscPerc  as [DiscPerc], E.TaxTypeID, MM.Tax , 
MM.Comments  as [Comments], MM.ContainerID  as [ContainerID], 
/*@LastLineID*/ null as [ComponentOfLineID], MM.Rank, M.ProjectID, M.DivID, MM.UseLandedCost  as [UseLandedCost],0 as [HandlingFeePerc],
MM.ReportCategoryID, null as [AssetID], MM.JobDepartmentID
FROM Job_Stock MM
LEFT JOIN Projects M 
ON MM.DocID = M.ProjectID
LEFT JOIN (SELECT Entityid, PriceListID, TaxTypeID  FROM Entity) E
ON M.Entityid = E.Entityid
LEFT JOIN (SELECT StockID, SoldbytoPurchasedByRatio FROM AccStock) STK
ON MM.StockID = STK.StockID 
WHERE MM.DocID =@ProjectID
AND ISNULL(MM.ComponentOfLineID,0) = @CurrentID
    

SET @CurrentID = (SELECT MIN(LineID) FROM Job_Stock WHERE DocID = @ProjectID and ISNULL(ComponentOfLineID,0) = 0 AND LineID > @CurrentID  AND (@JobLineIDs ='0' OR CharIndex( ',' + convert(varchar,LineID) +',' ,  ',' + @JobLineIDs + ',') > 0))
END
GO