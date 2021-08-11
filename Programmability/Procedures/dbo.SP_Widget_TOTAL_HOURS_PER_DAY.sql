SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_Widget_TOTAL_HOURS_PER_DAY](@StartDate datetime,@EndDate datetime)
AS
WITH Dates AS (

        SELECT

         ddate = CAST(@StartDate as date) --start date

        UNION ALL SELECT

         ddate = DATEADD(DAY, 1, CAST(ddate as date))

        FROM

         Dates

        WHERE

         CAST(ddate as date) < CAST(@EndDate as date) --end date

)
SELECT

      ddate,
      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS SalesCon,
	  S.StaffPicture,
      ROUND(CAST(SUM(ISNULL(DATEDIFF(HOUR,CL.clockin,Cl.ClockOut),0)) AS FLOAT),2) AS Hours

FROM (SELECT ddate FROM Dates) D

LEFT JOIN User_clockIn CL

      ON D.ddate = CONVERT(DATE,CL.ClockIN)

JOIN Users U

      ON U.UserID = Cl.UserID

JOIN Staff S

      ON S.StaffID = U.StaffID

            AND ISNULL(S.isActive,0) = 1

            AND ISNULL(S.isSalesConsultant,0) = 1

     

GROUP BY ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''),ddate,S.StaffPicture
OPTION (MAXRECURSION 1000) -- limit to max of 1000 days back
GO