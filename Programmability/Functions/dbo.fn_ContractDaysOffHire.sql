SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fn_ContractDaysOffHire](@DocID Bigint, @StartDate as datetime, @EndDate as datetime)
RETURNS float
AS

--Created by : Hal Fynn
--Created date : 2018/09/17 16:47
--Last modified by : Hal Fynn
--Last modified : 2018/09/17 16:47

/*
DECLARE @DocID as bigint = 792
DECLARE @StartDate as datetime = '2018/09/01'
DECLARE @EndDate as datetime = '2018/11/30'
*/

BEGIN


DECLARE @Start as datetime
DECLARE @End as datetime
DECLARE @BillSat as bit
DECLARE @BillSun as bit
DECLARE @BillPub as bit
DECLARE @BillHalf as bit
DECLARE @OffHireDays as Float

DECLARE @Days Table
(
CalDay  datetime,
OffHire int
)

--Calcualte the revised off-hire days
SET @BillSat = (SELECT Top 1 isnull(isSaturday,0) FROM Projects WHERE ProjectID = @DocID)
SET @BillSun = (SELECT Top 1 isnull(isSunday,0) FROM Projects WHERE ProjectID = @DocID)
SET @BillPub = (SELECT Top 1 isnull(isPublic,0) FROM Projects WHERE ProjectID = @DocID)
SET @BillHalf = (SELECT Top 1 isnull(isHalfDay,0) FROM Projects WHERE ProjectID = @DocID)
SET @Start = @StartDate
SET @End = @EndDate


WHILE @Start <= @End
BEGIN
INSERT INTO @Days (CalDay, OffHire)
SELECT @Start, CASE
WHEN datepart(dw,@Start) = 1 AND @BillSun = 0 THEN 1
WHEN datepart(dw,@Start) = 7 AND @BillSat = 0 THEN 1
ELSE 0
END
SET @Start = DateAdd(d, 1, @Start)
END

IF @BillPub = 0
BEGIN
UPDATE @Days
SET OffHire = 1
FROM @Days D
LEFT JOIN (SELECT * FROM PublicHoliday ) PH
ON
(Convert(varchar, D.CalDay,111) = convert(varchar ,PH.[Date],111) AND PH.thisYear = 1)
OR
(day(D.CalDay) = day(PH.[Date]) AND month(D.CalDay) = month(PH.[Date]) AND isnull(PH.thisYear,0) = 0)
WHERE PH.PublicHolidayID is not null
END

SET @OffHireDays = (SELECT SUM(isnull(OffHire,0)) FROM @Days)

RETURN isnull(@OffHireDays,0)



END
GO