SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[GetWorkingDaysInDateRange] (@startDate DATETIME, @endDate DATETIME)
RETURNS int
AS
BEGIN

DECLARE @Date as datetime
DECLARE @CalDay as datetime
DECLARE @Return as INT

SET @Date =  @endDate

-- STEP 1 : Populate a temporary calendar with ALL days in the desired range.
DECLARE @Calendar Table
(
id int Identity(1,1),
CalDay datetime,
IsHoliday bit,
IsWeekend bit
)
SET @CalDay = (SELECT dateadd(yyyy,-1,Min(isnull(LeaveOBDate,DateEmployed))) FROM Staff WHERE isnull(LeaveProfileID,0) > 0)
WHILE @CalDay < @Date
BEGIN

INSERT INTO @Calendar (CalDay,IsHoliday,IsWeekend)
SELECT @CalDay,0,0
SET @CalDay = DateAdd(d,1,@CalDay)
END

--Mark off public holidays
UPDATE @Calendar
SET IsHoliday = 1 
FROM @Calendar C
LEFT JOIN (SELECT * FROM PublicHoliday) PH
ON (C.CalDay = PH.[Date] AND isnull(ThisYear,0) = 1) OR (month(C.Calday) = month(PH.[Date]) AND day(C.Calday) = day(PH.[Date]) AND isnull(ThisYear,0) = 0)
WHERE PH.PublicHolidayID is not null

--Mark off weekends
UPDATE @Calendar
SET IsWeekend = 1
FROM @Calendar C
WHERE DATENAME(dw, C.CalDay) = 'Saturday' OR DATENAME(dw, C.CalDay) = 'Sunday'

SET @Return = (SELECT
  (8 * COUNT(*)) AS [Total Working Hours]
FROM @Calendar C
WHERE C.CalDay BETWEEN @startDate AND @endDate AND ISNULL(C.IsHoliday,0) = 0 AND ISNULL(C.IsWeekend,0) = 0)

RETURN @Return
END
GO