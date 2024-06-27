SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPremises]
(
    @ID INT = NULL,
    @Start INT,
    @Length INT,
    @SortColumn INT,
    @SortDir NVARCHAR(MAX),
    @Value VARCHAR(500),
    @CountryIDs VARCHAR(MAX) = NULL,
    @ProvinceIDs VARCHAR(MAX) = NULL,
    @CityIDs VARCHAR(MAX) = NULL,
    @AggregationIDs VARCHAR(MAX) = NULL,
    @FiberHoodIDs VARCHAR(MAX) = NULL,
    @BlockIDs VARCHAR(MAX) = NULL,
    @PoleIDs VARCHAR(MAX) = NULL,
    @MultiDwellingUnitIDs VARCHAR(MAX) = NULL,
    @UnitNumber VARCHAR(500) = NULL, -- New Parameter
    @FloorNumber VARCHAR(500) = NULL  -- New Parameter
)
AS
BEGIN
    -- Set default values for parameters if they are NULL
    IF @Start IS NULL SET @Start = 0;
    IF @Length IS NULL OR @Length = 0 SET @Length = 2147483647; -- Max value for INT
    IF @SortDir IS NULL SET @SortDir = 'desc';
    IF @SortColumn IS NULL SET @SortColumn = 0;

    IF @CountryIDs = '' SET @CountryIDs = NULL;
    IF @ProvinceIDs = '' SET @ProvinceIDs = NULL;
    IF @CityIDs = '' SET @CityIDs = NULL;
    IF @AggregationIDs = '' SET @AggregationIDs = NULL;
    IF @FiberHoodIDs = '' SET @FiberHoodIDs = NULL;
    IF @BlockIDs = '' SET @BlockIDs = NULL;
    IF @PoleIDs = '' SET @PoleIDs = NULL;
    IF @MultiDwellingUnitIDs = '' SET @MultiDwellingUnitIDs = NULL;

    -- Declare a temporary table to hold combined results
    CREATE TABLE #Results (
        ID INT,
        FriendlyName VARCHAR(500),
        GeoLocation geography,
        UnitNumber VARCHAR(500),
        FloorNumber VARCHAR(500),
        MultiDwellingUnitID INT,
        PoleID INT,
        BlockID INT,
        AggregationID INT,
        FiberHoodID INT,
        CityID INT,
        CityName VARCHAR(500),
        ProvinceID INT,
        ProvinceName VARCHAR(500),
        CountryID INT,
        CountryName VARCHAR(500),
        PoleName VARCHAR(500),      -- New Column
        BlockName VARCHAR(500),     -- New Column
        AggregationName VARCHAR(500),-- New Column
        FiberHoodName VARCHAR(500), -- New Column
        MDUName VARCHAR(500)        -- New Column
    );

    -- Insert data from AddPremises and join with AddCity, AddProvince, AddCountry, AddPole, AddBlock, AddAggregation, AddFiberHood, and AddMultiDwellingUnit
    INSERT INTO #Results (ID, FriendlyName, GeoLocation, UnitNumber, FloorNumber, MultiDwellingUnitID, PoleID, BlockID, AggregationID, FiberHoodID, CityID, CityName, ProvinceID, ProvinceName, CountryID, CountryName, PoleName, BlockName, AggregationName, FiberHoodName, MDUName)
    SELECT 
        p.ID,
        p.FriendlyName,
        p.GeoLocation,
        p.UnitNumber,
        p.FloorNumber,
        p.MultiDwellingUnitID,
        p.PoleID,
        p.BlockID,
        p.AggregationID,
        p.FiberHoodID,
        p.CityID,
        c.FriendlyName AS CityName,
        p.ProvinceID,
        pr.FriendlyName AS ProvinceName,
        p.CountryID,
        co.FriendlyName AS CountryName,
        pl.FriendlyName AS PoleName,             -- Join with AddPole
        bl.FriendlyName AS BlockName,            -- Join with AddBlock
        ag.FriendlyName AS AggregationName,      -- Join with AddAggregation
        fh.FriendlyName AS FiberHoodName,        -- Join with AddFiberHood
        mdu.FriendlyName AS MDUName              -- Join with AddMultiDwellingUnit
    FROM [dbo].[AddPremises] p
    LEFT JOIN [dbo].[AddCity] c ON p.CityID = c.ID
    LEFT JOIN [dbo].[AddProvince] pr ON p.ProvinceID = pr.ID
    LEFT JOIN [dbo].[AddCountry] co ON p.CountryID = co.ID
    LEFT JOIN [dbo].[AddPole] pl ON p.PoleID = pl.ID
    LEFT JOIN [dbo].[AddBlock] bl ON p.BlockID = bl.ID
    LEFT JOIN [dbo].[AddAggregation] ag ON p.AggregationID = ag.ID
    LEFT JOIN [dbo].[AddFiberHood] fh ON p.FiberHoodID = fh.ID
    LEFT JOIN [dbo].[AddMultiDwellingUnit] mdu ON p.MultiDwellingUnitID = mdu.ID
    WHERE 
        (@ID IS NULL OR p.ID = @ID)
        AND (@CountryIDs IS NULL OR p.CountryID IN (SELECT Item FROM dbo.SplitString(@CountryIDs, ',')))
        AND (@ProvinceIDs IS NULL OR p.ProvinceID IN (SELECT Item FROM dbo.SplitString(@ProvinceIDs, ',')))
        AND (@CityIDs IS NULL OR p.CityID IN (SELECT Item FROM dbo.SplitString(@CityIDs, ',')))
        AND (@AggregationIDs IS NULL OR p.AggregationID IN (SELECT Item FROM dbo.SplitString(@AggregationIDs, ',')))
        AND (@FiberHoodIDs IS NULL OR p.FiberHoodID IN (SELECT Item FROM dbo.SplitString(@FiberHoodIDs, ',')))
        AND (@BlockIDs IS NULL OR p.BlockID IN (SELECT Item FROM dbo.SplitString(@BlockIDs, ',')))
        AND (@PoleIDs IS NULL OR p.PoleID IN (SELECT Item FROM dbo.SplitString(@PoleIDs, ',')))
        AND (@MultiDwellingUnitIDs IS NULL OR p.MultiDwellingUnitID IN (SELECT Item FROM dbo.SplitString(@MultiDwellingUnitIDs, ',')))
        AND (@Value IS NULL OR p.FriendlyName LIKE '%' + @Value + '%')
        AND (@UnitNumber IS NULL OR p.UnitNumber LIKE '%' + @UnitNumber + '%') -- New Filter
        AND (@FloorNumber IS NULL OR p.FloorNumber LIKE '%' + @FloorNumber + '%'); -- New Filter
       

    -- Apply filtering based on @Value
    DECLARE @FilteredResults TABLE (
        ROW_COUNT INT,
        [Key] INT,
        ID INT,
        FriendlyName VARCHAR(500),
        GeoLocation geography,
        UnitNumber VARCHAR(500),
        FloorNumber VARCHAR(500),
        MultiDwellingUnitID INT,
        PoleID INT,
        BlockID INT,
        AggregationID INT,
        FiberHoodID INT,
        CityID INT,
        CityName VARCHAR(500),
        ProvinceID INT,
        ProvinceName VARCHAR(500),
        CountryID INT,
        CountryName VARCHAR(500),
        PoleName VARCHAR(500),
        BlockName VARCHAR(500),
        AggregationName VARCHAR(500),
        FiberHoodName VARCHAR(500),
        MDUName VARCHAR(500)
    );

    INSERT INTO @FilteredResults
    SELECT 
        COUNT(*) OVER() AS ROW_COUNT,
        ROW_NUMBER() OVER (ORDER BY 
            CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN ID END,
            CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN ID END DESC,
            CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN FriendlyName END,
            CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN FriendlyName END DESC
        ) AS [Key],
        ID,
        FriendlyName,
        GeoLocation,
        UnitNumber,
        FloorNumber,
        MultiDwellingUnitID,
        PoleID,
        BlockID,
        AggregationID,
        FiberHoodID,
        CityID,
        CityName,
        ProvinceID,
        ProvinceName,
        CountryID,
        CountryName,
        PoleName,
        BlockName,
        AggregationName,
        FiberHoodName,
        MDUName
    FROM #Results;

    -- Select the required records based on @Start and @Length
    SELECT 
        ROW_COUNT,
        ID,
        FriendlyName,
        GeoLocation,
        UnitNumber,
        FloorNumber,
        MultiDwellingUnitID,
        PoleID,
        BlockID,
        AggregationID,
        FiberHoodID,
        CityID,
        CityName,
        ProvinceID,
        ProvinceName,
        CountryID,
        CountryName,
        PoleName,
        BlockName,
        AggregationName,
        FiberHoodName,
        MDUName
    FROM @FilteredResults
    WHERE [Key] > @Start AND ([Key] <= (@Length + @Start) OR @Length = -1);

    -- Drop the temporary table
    DROP TABLE #Results;

END
GO