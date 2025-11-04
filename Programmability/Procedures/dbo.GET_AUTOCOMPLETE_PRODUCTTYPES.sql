SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GET_AUTOCOMPLETE_PRODUCTTYPES]
    @SearchTerm NVARCHAR(200) = NULL,
    @Page INT = 1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = ( @Page - 1 ) * 20;

    ;WITH Filtered AS
    (
        SELECT
            CL.LookupID AS id,
            CL.Value AS text
        FROM Lookup CL
        WHERE
            CL.Class = 'StockType'
            AND (
                @SearchTerm IS NULL
                OR CL.Value LIKE '%' + @SearchTerm + '%'
            )
    )
    SELECT 
        COUNT(*) OVER() AS total,
        id,
        text
    FROM Filtered
    ORDER BY text
    OFFSET @Offset ROWS FETCH NEXT 20 ROWS ONLY;
END
GO