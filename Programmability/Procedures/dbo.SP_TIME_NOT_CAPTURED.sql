SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_TIME_NOT_CAPTURED] (@StartDate datetime,@EndDate datetime)
AS
--time not captured report

SET ANSI_WARNINGS OFF
SET NOCOUNT ON


--DECLARE @StartDate datetime
--DECLARE @EndDate datetime
DECLARE @DayPart char(5) -- support 'day','month','year','hour', default 'day'  
  
--SET @StartDate = {StartDate}
--SET @EndDate = {EndDate}
SET @DayPart  = 'Day'
  
DECLARE @Result Table
(
  [Date] datetime
)

  Declare @CurrentDate datetime
  Set @CurrentDate=@StartDate
  While @CurrentDate<=@EndDate
  Begin
    Insert Into @Result Values (@CurrentDate)
    Select @CurrentDate=
    Case
    When @DayPart='year' Then DateAdd(yy,1,@CurrentDate)
    When @DayPart='month' Then DateAdd(mm,1,@CurrentDate)
    When @DayPart='hour' Then DateAdd(hh,1,@CurrentDate)
    Else
      DateAdd(dd,1,@CurrentDate)
    End
  End


SELECT DISTINCT
	ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,'') AS StaffName,
	S.StaffNum,
	CONVERT(Varchar,R.Date,111) AS DateNotCaptured
FROm Staff S
CROSS JOIN @Result R
LEFT JOIN Users U
	On U.StaffID = S.StaffID
LEFT JOIN UserDivisions UD
	On UD.UserID = U.UserID
LEFT JOIN Timesheet T
	On U.UserID = T.DeveloperID AND CONVERT(Varchar,R.Date,111) = CONVERT(Varchar,T.TimesheetDate ,111)
WHERE	T.TimesheetID IS NULL AND 
		S.isActive = 1 AND
		((DATEPART(dw, R.Date) + @@DATEFIRST) % 7) NOT IN (0, 1)
		--{Where}
ORDER BY ISNULL(U.FirstName,'') + ' ' + ISNULL(U.Surname,''),S.StaffNum, CONVERT(Varchar,R.Date,111)

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO