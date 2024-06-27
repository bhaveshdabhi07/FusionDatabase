SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetAllRegion]    
(    
    @Start AS INT,    
    @Length AS INT,    
    @SortColumn AS INT,    
    @SortDir AS NVARCHAR(MAX),    
    @Class AS VARCHAR(500),    
    @Value AS VARCHAR(500)    
)    
AS   
BEGIN    
    -- Set default values for parameters if they are NULL
    IF @Start IS NULL SET @Start = 0    
    IF @Length = 0 SET @Length = 2147483647    
    IF @SortDir IS NULL SET @SortDir = 'desc'    
    IF @SortColumn IS NULL SET @SortColumn = 0    
    
    -- Declare a temporary table to hold combined results
    CREATE TABLE #Results (
        ID INT,
        FriendlyName VARCHAR(500),
        Class VARCHAR(500)
    )
    
    -- Insert data from AddCountry, AddCity, and AddProvince into #Results
    INSERT INTO #Results (ID, FriendlyName, Class)
    SELECT ID, FriendlyName, 'Country' AS Class FROM AddCountry
    UNION ALL
    SELECT ID, FriendlyName, 'City' AS Class FROM AddCity
    UNION ALL
    SELECT ID, FriendlyName, 'Province' AS Class FROM AddProvince
    UNION ALL
    SELECT ID, FriendlyName, 'Aggregation' AS Class FROM AddAggregation
    UNION ALL
    SELECT ID, FriendlyName, 'Fiberhood' AS Class FROM AddFiberHood
    UNION ALL
    SELECT ID, FriendlyName, 'Block' AS Class FROM AddBlock

    
    -- Apply filtering based on @Class and @Value
    DECLARE @FilteredResults TABLE (
        ROW_COUNT INT,
        [Key] INT,
        ID INT,
        FriendlyName VARCHAR(500),
        Class VARCHAR(500)
    )
    
    INSERT INTO @FilteredResults
    SELECT 
        COUNT(*) OVER() AS ROW_COUNT,
        ROW_NUMBER() OVER (ORDER BY 
            CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN Class END,
            CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN Class END DESC,
            CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN FriendlyName END,
            CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN FriendlyName END DESC
        ) AS [Key],
        ID,
        FriendlyName,
        Class
    FROM #Results
    WHERE 
        (@Class IS NULL OR Class LIKE '%' + @Class + '%') AND
        (@Value IS NULL OR FriendlyName LIKE '%' + @Value + '%')
    
    -- Select the required records based on @Start and @Length
    SELECT 
        ROW_COUNT,
        ID,
        FriendlyName,
        Class
    FROM @FilteredResults
    WHERE [Key] > @Start AND ([Key] <= (@Length + @Start) OR @Length = -1)
    
    -- Drop the temporary table
    DROP TABLE #Results
END
GO