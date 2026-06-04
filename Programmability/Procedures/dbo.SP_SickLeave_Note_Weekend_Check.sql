SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE  PROCEDURE [dbo].[SP_SickLeave_Note_Weekend_Check]
(
	@StaffID int,
	@LeaveStartDate datetime,
	@LeaveEndDate datetime
)

AS

---------------------------------------
--Created By : ???
--Created Date : ???
--Modified By : Freddy
--Modified Date : 2026-03-17
--Comments : Added Check for separate Leave entries in consecutive Order

---------------------------------------


--DECLARE @StaffID int = 1
--DECLARE @LeaveStartDate datetime = '2026-04-07'
--DECLARE @LeaveEndDate datetime = '2026-04-07'

DECLARE @ExcludeMondayFridayOnDocUpload varchar(10) = (Select SettingValue From SystemSetting LD where SettingName = 'EXCLUDE_MONDAY_FRIDAY_FROM_DOC_UPLOAD')

DECLARE @CountryID int = (Select LD.CountryID From LeaveProfileDetails LD Left Join Staff S ON LD.LeavedefaultID = S.LeaveProfileID where StaffID = @StaffID)
DECLARE @RequiresSickNote bit = 0

DECLARE @CountryName varchar(max) = (Select Value From Lookup where LookupID = @CountryID)

DECLARE @SickLeaveTypeID int = (Select Top 1 LeaveTypeID From LeaveType Where LeaveType LIKE '%Sick%')

DECLARE @SickCal as TABLE
(
	ID int IDENTITY(1,1),
	DateStamp date,
	DayNme int,
	Holiday bit,
	Sick int
)

DECLARE @Min date = DateAdd(day,-7,Convert(date,@LeaveStartDate))
DECLARE @Max date = DateAdd(day,7,Convert(date,@LeaveEndDate))

WHILE (@Min <= @Max)
BEGIN
Insert Into @SickCal (DateStamp, DayNme, Holiday, Sick)
Select
@Min,
DATEPART(dw,@Min),
0,
0

SET @Min = DateAdd(day,1,@Min)


END

--Deletes Saturdays and Sundays - Yes it is hardcoded for now, but we plan to rebuild this whole function
Delete From @SickCal Where DayNme IN (1,7)

DECLARE @MinID int = (Select MIN(ID) From @SickCal)
DECLARE @MaxID int = (Select MAX(ID) From @SickCal)

DECLARE @MinDate date = (Select DateStamp From @SickCal Where ID = @MinID)

WHILE (@MinID <= @MaxID)
BEGIN
Update S
Set Sick = 1
From @SickCal S
Left Join Leave L
ON L.UserID = @StaffID
AND L.LeaveTypeID = @SickLeaveTypeID
AND (@MinDate BETWEEN Convert(date,L.StartDate) AND Convert(date,L.EndDate) OR @MinDate = Convert(date,L.StartDate))
AND ISNULL(L.IsRejected,0) = 0
Where L.LeaveID IS NOT NULL
AND S.ID = @MinID

Update S
Set Holiday = 1
From @SickCal S
Left Join PublicHoliday PH
ON DATEPART(month,S.DateStamp) = DatePart(month,PH.[Date]) AND DatePart(day,S.DateStamp) = DatePart(day,PH.[Date])
AND ISNULL(PH.thisYear,0) = 0
Left Join PublicHoliday PHH
ON S.DateStamp = Convert(date,PHH.[Date])
AND PHH.thisYear = 1
Where PH.PublicHolidayID IS NOT NULL OR PHH.PublicHolidayID IS NOT NULL
AND S.ID = @MinID


SET @MinID = (Select MIN(ID) From @SickCal  Where ID > @MinID)
SET @MinDate = (Select DateStamp From @SickCal Where ID = @MinID)
END

Delete From @SickCal Where Holiday = 1

DECLARE @Call as table
(
	Datestamp date,
	SickNote bit
)

IF(@ExcludeMondayFridayOnDocUpload = 'TRUE')
BEGIN
	Declare @CallStartDate datetime=@LeaveStartDate
	Declare @CallEndDate datetime=DateAdd(Day,1,@LeaveEndDate)
	WHILE (@CallStartDate < @CallEndDate)
	BEGIN
		Insert into @Call (Datestamp, SickNote)
		Select
		@LeaveStartDate,
		CASE 
			WHEN DateName(dw,@CallStartDate) IN ('Monday','Friday') 
			THEN 1 
			ELSE 0 
		END
		SET @CallStartDate =DateAdd(Day,1,@CallStartDate)
	END
END

--2 Or More days
IF (DATEDIFF(day,@LeaveStartDate,@LeaveEndDate) >= 2)
BEGIN
Set @RequiresSickNote = 1
END


--2 or more days for different leave entries
DECLARE @SickCheck int = (Select 
							PrevStatus + PrevPrevStatus + PrevPrevPrevStatus + NextStatus + NextNextStatus 
						  From (Select
									*,
									LAG(Sick, 1) OVER (Order By ID) as PrevStatus,
									LAG(Sick, 2) OVER (Order BY ID) as PrevPrevStatus,
									LAG(Sick, 3) OVER (Order BY ID) as PrevPrevPrevStatus,
									LEAD(Sick, 1) OVER (Order By ID) as NextStatus,
									LEAD(Sick, 2) OVER (Order By ID) as NextNextStatus
									From @SickCal
									) A
							Where A.DateStamp = Convert(date,@LeaveStartDate))

IF (@SickCheck >= 2)
BEGIN
	Set @RequiresSickNote = 1
END



--if any of the day range is  having SickNote enforcment
IF ((Select Count(SickNote) From @Call where SickNote=1)=1)
BEGIN
Set @RequiresSickNote = 1
END

--Only Apply to South Africa
IF (@CountryName <> 'South Africa')
BEGIN
Set @RequiresSickNote = 0
END

Select @RequiresSickNote as [RequiresSickNote]