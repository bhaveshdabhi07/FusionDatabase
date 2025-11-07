SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_VISIONYACHTS_GET_AUTOCOMPLETE_PRODUCTTYPES]
    @SearchTerm NVARCHAR(200) = NULL,
    @Page INT = 1
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @EscapedSearchTerm NVARCHAR(200) = REPLACE(REPLACE(REPLACE(@SearchTerm, '\', '\\'), '%', '\%'), '_', '\_');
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
                OR CL.Value LIKE '%' + @EscapedSearchTerm + '%' ESCAPE '\'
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