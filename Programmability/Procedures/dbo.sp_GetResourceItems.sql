SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[sp_GetResourceItems]
    @UserID INT,
    @isInActive BIT = NULL,
    @Code NVARCHAR(MAX) = NULL,
    @Description NVARCHAR(MAX) = NULL,
    @Source NVARCHAR(MAX) = NULL,
    @Manufacturer NVARCHAR(MAX) = NULL,
    @Barcode NVARCHAR(MAX) = NULL,
    @TypeIDs NVARCHAR(MAX) = NULL,
    @SubTypeIDs NVARCHAR(MAX) = NULL,
    @SubSubTypeIDs NVARCHAR(MAX) = NULL,
    @ItemConfig NVARCHAR(MAX) = NULL,
    @B2BGroupIDs NVARCHAR(MAX) = NULL,
    @PriceCategoryID INT = NULL,
    @PriceCategoryIDList NVARCHAR(MAX) = NULL,
    @EntityName NVARCHAR(MAX) = NULL,
    @AdditionalDetails NVARCHAR(MAX) = NULL,
    @iDisplayStart INT,
    @iDisplayLength INT,
    @iSortingCols INT,
    @sSortDir_0 NVARCHAR(MAX) = NULL,
    @iSortCol_0 INT,
    @GlGroupIDs NVARCHAR(MAX),
    @ValuationIDs NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    -- Convert CSV strings to tables
    DECLARE @GlGroupTable TABLE (ID INT);
    INSERT INTO @GlGroupTable (ID)
    SELECT item FROM SplitString(@GlGroupIDs, ',');

    DECLARE @ValuationTable TABLE (ID INT);
    INSERT INTO @ValuationTable (ID)
    SELECT item FROM SplitString(@ValuationIDs, ',');

    -- Temporary table to store the intermediate results
    SELECT 
        r.ID,
        MAX(asp.StockPriceId) AS StockPriceID,
        r.Code,
        r.Description,
        r.Type,
        r.TypeID,
        r.GLGroupID,
        r.SoldIn,
        r.SoldinID,
        r.ValuationMethodID,
        r.Vat,
        r.VatID,
        r.Ratio,
        r.PurchasedIn,
        r.PurchasedInID,
        MAX(asp.PriceCategoryID) AS PriceCategoryID,
        (SELECT MAX(lkp.LookupID) FROM Lookup lkp WHERE lkp.Class = 'PriceCategory' AND lkp.LookupID = MAX(asp.PriceCategoryID)) AS PriceCategory,
        MAX(asp.CostPriceEx) AS BulkStockPrice,
        MAX(asp.SellingPriceEx) AS SellingPriceEx, 
        r.TaxTypeID,
        COALESCE(NULLIF(r.TaxPercentage, 0), (SELECT TaxPercentage FROM AccTaxType WHERE IsDefault = 1)) AS TaxPercentage,
        r.StockImage,
        r.B2BGroupName,
        r.IsHidden,
        r.SubLinkLookupID,
        r.IsTangible AS isTangible,
        r.Additional5Name,
        r.Additional6Name,
        r.B2BGroupID
    INTO #TempResource
    FROM V_RESOURCE_LIST r
    LEFT JOIN AccStockPrice asp ON r.ID = asp.StockId
    LEFT JOIN Lookups pricat ON asp.PriceCategoryID = pricat.LookupID
    WHERE (r.IsHidden = @isInActive OR @isInActive IS NULL)
        AND (r.Code LIKE '%' + @Code + '%' OR @Code IS NULL)
        AND (r.Description LIKE '%' + @Description + '%' OR @Description IS NULL)
        AND (r.ResourceSourceName LIKE '%' + @Source + '%' OR @Source IS NULL)
        AND (r.ManufacturerName LIKE '%' + @Manufacturer + '%' OR @Manufacturer IS NULL)
        AND (r.Barcode LIKE '%' + @Barcode + '%' OR @Barcode IS NULL)
        AND (r.TypeID IN (SELECT item FROM SplitString(@TypeIDs, ',')) OR @TypeIDs IS NULL)
        AND (r.SubTypeID IN (SELECT item FROM SplitString(@SubTypeIDs, ',')) OR @SubTypeIDs IS NULL)
        AND (r.SubLinkLookupID IN (SELECT item FROM SplitString(@SubSubTypeIDs, ',')) OR @SubSubTypeIDs IS NULL)
        AND (r.B2BGroupID IN (SELECT item FROM SplitString(@B2BGroupIDs, ',')) OR @B2BGroupIDs ='0')
        AND (asp.PriceCategoryID = @PriceCategoryID OR @PriceCategoryID IS NULL)
        AND (asp.PriceCategoryID IN (SELECT item FROM SplitString(@PriceCategoryIDList, ',')) OR @PriceCategoryIDList IS NULL)
        AND (r.Additional1 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional2 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional3 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional4 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional5Name LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional6Name LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional7 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional8 LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional9Name LIKE '%' + @AdditionalDetails + '%' OR
             r.Additional10Name LIKE '%' + @AdditionalDetails + '%' OR
             @AdditionalDetails IS NULL)
    GROUP BY 
        r.ID, r.Code, r.Description, r.Type, r.TypeID, r.GLGroupID, r.SoldIn, r.SoldinID,
        r.ValuationMethodID, r.Vat, r.VatID, r.Ratio, r.PurchasedIn, r.PurchasedInID, 
        r.TaxTypeID, r.TaxPercentage, r.StockImage, r.B2BGroupName, r.IsHidden, r.SubLinkLookupID,
        r.IsTangible, r.Additional5Name, r.Additional6Name, r.B2BGroupID

    -- Apply sorting and pagination
    SELECT 
        * 
    FROM 
        (
            SELECT 
                *,
                ROW_NUMBER() OVER (
                    ORDER BY 
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 1 AND @sSortDir_0 = 'asc' THEN r.Code END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 1 AND @sSortDir_0 = 'desc' THEN r.Code END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 2 AND @sSortDir_0 = 'asc' THEN r.Description END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 2 AND @sSortDir_0 = 'desc' THEN r.Description END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 3 AND @sSortDir_0 = 'asc' THEN r.Type END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 3 AND @sSortDir_0 = 'desc' THEN r.Type END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 4 AND @sSortDir_0 = 'asc' THEN CHARINDEX(CAST(r.GLGroupID AS NVARCHAR(MAX)), @GlGroupIDs) END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 4 AND @sSortDir_0 = 'desc' THEN CHARINDEX(CAST(r.GLGroupID AS NVARCHAR(MAX)), @GlGroupIDs) END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 5 AND @sSortDir_0 = 'asc' THEN r.PurchasedInID END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 5 AND @sSortDir_0 = 'desc' THEN r.PurchasedInID END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 6 AND @sSortDir_0 = 'asc' THEN r.SoldinID END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 6 AND @sSortDir_0 = 'desc' THEN r.SoldinID END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 7 AND @sSortDir_0 = 'asc' THEN CHARINDEX(CAST(r.ValuationMethodID AS NVARCHAR(MAX)), @ValuationIDs) END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 7 AND @sSortDir_0 = 'desc' THEN CHARINDEX(CAST(r.ValuationMethodID AS NVARCHAR(MAX)), @ValuationIDs) END DESC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 8 AND @sSortDir_0 = 'asc' THEN r.Vat END ASC,
                        CASE WHEN @iSortingCols = 1 AND @iSortCol_0 = 8 AND @sSortDir_0 = 'desc' THEN r.Vat END DESC,
                        r.Description
                ) AS RowNum,
                COUNT(r.ID) OVER() AS Total
            FROM #TempResource r
        ) AS TempResult
    WHERE RowNum BETWEEN @iDisplayStart + 1 AND @iDisplayStart + @iDisplayLength
    ORDER BY RowNum;

    -- Return the count of the total rows
    SELECT COUNT(*) FROM #TempResource;

    DROP TABLE #TempResource;
END
GO