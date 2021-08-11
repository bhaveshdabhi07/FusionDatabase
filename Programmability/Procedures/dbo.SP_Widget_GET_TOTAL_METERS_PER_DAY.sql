SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE PROCEDURE [dbo].[SP_Widget_GET_TOTAL_METERS_PER_DAY](@StartDate datetime,@EndDate datetime,@SalesConID nvarchar(max))
AS
WITH Dates AS (
        SELECT
         ddate = CAST(@StartDate as date) --start date
        UNION ALL SELECT
         ddate = DATEADD(DAY, 1, CAST(ddate as date))
        FROM
         Dates
        WHERE
         CAST(ddate as date) < CAST(@EndDate as Date) --end date
)

SELECT
      D.DDate,
      SUM(ROUND(([MAX]-[MIN])/1000,2)) AS [ODOReading]
FROM Dates D
LEFT JOIN
            (Select
                  MAX(lt.Odometer) AS MAX,
                  MIN(lt.Odometer) AS MIN,
                  CONVERT(DATE, lt.TimeSTAMP) AS DDATE
            From LocationTracker lt
			JOIN User_clockIn uc on lt.User_clockInId = uc.ID
            Where lt.IsMoving = 1
			AND (@SalesConID is null OR CharIndex(',' + convert(varchar, uc.UserID) +',' ,  ',' + @SalesConID + ',') > 0)
            Group By CONVERT(DATE, lt.TimeSTAMP)) L
      ON D.Ddate = L.DDATE
GROUP BY D.DDate
OPTION (MAXRECURSION 1000) -- limit to max of 1000 days back
GO