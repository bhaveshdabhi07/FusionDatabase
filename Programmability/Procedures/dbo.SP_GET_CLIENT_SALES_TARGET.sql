SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GET_CLIENT_SALES_TARGET]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@EntityID int)
AS

DECLARE @Count			as int
DECLARE @SSQL			as varchar(8000)

IF OBJECT_ID('tempdb.dbo.#TarTemp', 'U') IS NOT NULL
BEGIN
DROP TABLE #TarTemp
--PRINT 'DONE'
END
IF OBJECT_ID('tempdb.dbo.#WIP', 'U') IS NOT NULL
BEGIN
DROP TABLE #WIP
--PRINT 'DONE'
END

CREATE TABLE #TarTemp 
(
	[ROWNum] int,
	[RowCount] int,
	[EntityID] int,
	[Year] int
)

SET @Count = 0

WHILE @Count <= 12 
BEGIN
	SET @SSQL = 
	(SELECT ' ALTER  TABLE #TarTemp ADD [' +  CASE @Count
	WHEN 1 THEN 'January'
	WHEN 2 THEN 'February'
	WHEN 3 THEN 'March'
	WHEN 4 THEN 'April'
	WHEN 5 THEN 'May'
	WHEN 6 THEN 'June'
	WHEN 7 THEN 'July'
	WHEN 8 THEN 'August'
	WHEN 9 THEN 'September'
	WHEN 10 THEN 'October'
	WHEN 11 THEN 'November'
	WHEN 12 THEN 'December'
	END + '] FLOAT')
	EXEC (@SSQL)
	SET @Count = @Count + 1

END

CREATE TABLE #WIP 
(
	[EntityID] INT,
	[Year] INT,
	Month1 FLOAT,
	Month2 FLOAT,
	Month3 FLOAT,
	Month4 FLOAT,
	Month5 FLOAT,
	Month6 FLOAT,
	Month7 FLOAT,
	Month8 FLOAT,
	Month9 FLOAT,
	Month10 FLOAT,
	Month11 FLOAT,
	Month12 FLOAT
)

INSERT INTO #WIP
SELECT 
	A.[EntityID] ,
	A.[Year],
	CASE WHEN A.[Month] = 'January' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month1],
	CASE WHEN A.[Month] = 'Fabruary' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month2],
	CASE WHEN A.[Month] = 'March' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month3],
	CASE WHEN A.[Month] = 'April' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month4],
	CASE WHEN A.[Month] = 'May' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month5],
	CASE WHEN A.[Month] = 'June' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month6],
	CASE WHEN A.[Month] = 'July' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month7],
	CASE WHEN A.[Month] = 'August' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month8],
	CASE WHEN A.[Month] = 'September' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month9],
	CASE WHEN A.[Month] = 'October' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month10],
	CASE WHEN A.[Month] = 'November' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month11],
	CASE WHEN A.[Month] = 'December' THEN  (ISNULL(A.[Target],0)) ELSE 0 END as [Month12]
FROM 
	(
	SELECT 
			EntityID,
			C.FinYear as [Year],
			C.[Month],
			C.[Target]
		FROM Client_Sales_Target C
		where C.EntityID = @EntityID
) A

INSERT INTO #TarTemp 
SELECT 
	ROW_NUMBER() OVER(ORDER BY USer) as [ROWNUM],
	0,
	A.EntityID,
	A.Year,
	A.Month1,
	A.Month2,
	A.Month3,
	A.Month4,
	A.Month5,
	A.Month6,
	A.Month7,
	A.Month8,
	A.Month9,
	A.Month10,
	A.Month11,
	A.Month12
	
FROM 
(
	SELECT 
		A.EntityID,
		A.[Year],
		SUM(A.Month1) AS [Month1] ,
		SUM(A.Month2) AS [Month2] ,
		SUM(A.Month3) AS [Month3] ,
		SUM(A.Month4) AS [Month4] ,
		SUM(A.Month5) AS [Month5] ,
		SUM(A.Month6) AS [Month6] ,
		SUM(A.Month7) AS [Month7] ,
		SUM(A.Month8) AS [Month8] ,
		SUM(A.Month9) AS [Month9] ,
		SUM(A.Month10) AS [Month10] ,
		SUM(A.Month11) AS [Month11] ,
		SUM(A.Month12) AS [Month12]
	FROM #WIP A
	GROUP BY 
		A.EntityID,
		A.Year
) A

set @Count = (select COUNT(ROWNum) from #TarTemp)

update #TarTemp
set [RowCount] = @Count

SELECT *
FROM #TarTemp T
order by
CASE WHEN @SortBy = 0 AND @SortOrder is null
THEN T.Year END DESC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'asc'
THEN T.Year END ASC,
  CASE WHEN @SortBy = 1 AND @SortOrder = 'desc'
THEN T.Year END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'asc'
THEN T.January END ASC,
  CASE WHEN @SortBy = 2 AND @SortOrder = 'desc'
THEN  T.January END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'asc'
THEN T.February END ASC,
  CASE WHEN @SortBy = 3 AND @SortOrder = 'desc'
THEN T.February END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'asc'
THEN T.March END ASC,
  CASE WHEN @SortBy = 4 AND @SortOrder = 'desc'
THEN T.March END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'asc'
THEN T.April END ASC,
  CASE WHEN @SortBy = 5 AND @SortOrder = 'desc'
THEN T.April END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'asc'
THEN T.May END ASC,
  CASE WHEN @SortBy = 6 AND @SortOrder = 'desc'
THEN T.May END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'asc'
THEN T.June END ASC,
  CASE WHEN @SortBy = 7 AND @SortOrder = 'desc'
THEN T.June END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'asc'
THEN T.July END ASC,
  CASE WHEN @SortBy = 8 AND @SortOrder = 'desc'
THEN T.July END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'asc'
THEN T.August END ASC,
  CASE WHEN @SortBy = 9 AND @SortOrder = 'desc'
THEN T.August END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'asc'
THEN T.September END ASC,
  CASE WHEN @SortBy = 10 AND @SortOrder = 'desc'
THEN T.September END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'asc'
THEN T.October END ASC,
  CASE WHEN @SortBy = 11 AND @SortOrder = 'desc'
THEN T.October END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'asc'
THEN T.November END ASC,
  CASE WHEN @SortBy = 12 AND @SortOrder = 'desc'
THEN T.November END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'asc'
THEN T.December END ASC,
  CASE WHEN @SortBy = 13 AND @SortOrder = 'desc'
THEN T.December END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO