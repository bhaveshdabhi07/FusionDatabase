SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fn_GetWorkHours](@UserID INT,@DateFrom as datetime, @DateTo as DateTime)
RETURNS FLOAT
AS
BEGIN

--Created by : Hal Fynn
--Last modified : 2019/11/22 15:38
--Modified By : Hal Fynn
--Last Modified : 2019/11/22 15:38

/*
DECLARE @UserID as INT = 1
DECLARE @DateFrom as datetime = '2019/01/01'
DECLARE @DateTo as DateTime = '2019/01/31'
*/

-- STEP 1 : Populate a temporary calendar with ALL days in the desired range.
DECLARE @CalDay as date
DECLARE @TotalHours as float

DECLARE @Calendar  AS TABLE
(
CalDay datetime NOT NULL,
IsWorkingDay bit,
WorkingHours float
)

SET @CalDay = @DateFrom
WHILE @CalDay <= @DateTo
BEGIN
INSERT INTO @Calendar (CalDay,IsWorkingDay,WorkingHours)
SELECT  @CalDay, 0,0
SET @CalDay = DateAdd(d,1,@CalDay)
END

-- STEP 2 : Mark the working days, excluding public holidays
UPDATE @Calendar
SET IsWorkingDay = 1,
WorkingHours = isnull(LPD.HoursPerDay, 8)
FROM  @Calendar C
CROSS JOIN (SELECT UserID, StaffID  FROM Users WHERE UserID = @UserID) U
LEFT JOIN (SELECT StaffID, LeaveProfileID, CountryID   FROM Staff) S
ON U.StaffID = S.StaffID
LEFT JOIN (SELECT * FROM LeaveProfileDetails) LPD
ON S.LeaveProfileID =  LPD.LeavedefaultID
LEFT JOIN (SELECT * FROM PublicHoliday WHERE thisYear = 1 and isnull(IsOptional ,0) = 0) PHTY
ON PHTY.CountryID = isnull(LPD.CountryID,S.CountryID)
AND Cast(PHTY.[Date] as date )  = C.CalDay
LEFT JOIN (SELECT * FROM PublicHoliday WHERE isnull(thisYear,0) = 0 and isnull(IsOptional  ,0) = 0) PHEY
ON PHEY.CountryID = isnull(LPD.CountryID,S.CountryID)
AND Month(PHEY.[Date])=  Month(C.CalDay ) AND Day(PHEY.[Date]) = day(C.CalDay )
WHERE charindex(convert(varchar,DatePart(weekday, C.CalDay)), isnull(LPD.WorkDays,'2,3,4,5,6,'),0) > 0
AND PHTY.PublicHolidayID is null
AND PHEY.PublicHolidayID is null


SET @TotalHours = (SELECT sum(WorkingHours) FROM @Calendar )

RETURN  @TotalHours


END
GO