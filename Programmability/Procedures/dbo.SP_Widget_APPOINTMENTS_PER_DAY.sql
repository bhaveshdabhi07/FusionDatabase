SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Widget_APPOINTMENTS_PER_DAY](@StartDate datetime,@EndDate datetime,@SalesConID nvarchar(max),@AppointmentTypeID int)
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

      D.DDate,

      COUNT(A.AppointmentID) AS Appointments

FROM Dates D

LEFT JOIN (SELECT * FROM Appointment WHERE
(@SalesConID is null OR CharIndex(',' + convert(varchar, ForUserID) +',' ,  ',' + @SalesConID + ',') > 0)
AND (@AppointmentTypeID IS NULL OR AppointmentType = @AppointmentTypeID)) A

      ON CONVERT(DATE,A.ActualStartDate ) = D.DDate

GROUP BY D.DDate

 

OPTION (MAXRECURSION 1000) -- limit to max of 1000 days back
GO