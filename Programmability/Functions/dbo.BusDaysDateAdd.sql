SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[BusDaysDateAdd] 
(
   @FromDate datetime,
   @DaysToAdd int
)
RETURNS datetime
AS
BEGIN
   DECLARE @Result datetime

SET @Result = DATEADD(DAY, (@DaysToAdd % 5) +
                                             CASE ((@@DATEFIRST + DATEPART(WEEKDAY, @FromDate) + (@DaysToAdd % 5)) % 7)
                                               WHEN 0 THEN 2
                                               WHEN 1 THEN 1
                                               WHEN 2 THEN 2
                                               ELSE 0
                                             END, DATEADD(WEEK, (@DaysToAdd / 5), @FromDate))

RETURN @Result
END
GO