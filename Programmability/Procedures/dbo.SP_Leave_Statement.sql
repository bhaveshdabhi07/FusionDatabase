SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_Leave_Statement] (
@StaffID nvarchar(max),
@DateFrom datetime,
@ToDate datetime,
@LeaveType varchar(50))
AS

/*************************Test Params**********************/
--DECLARE @StafFID int = 1
--DECLARE @DateFrom datetime = '2018-07-01 00:00:00.000'
--DECLARE @ToDate datetime = '2020-07-13 23:59:59.999'
--DECLARE @LeaveType varchar(50) = 'Annual'


/***********************************************************/



/***************************************************************************
Created by		:	Hal Fynn
Created date	:	2015/01/01 00:00
Last modified by:	Freddy Schlechter
Last modified	:	2020/07/13 14:19

DO NOT MAKE A SINGLE CHANGE TO THIS VIEW!!! EVER!!!!
***************************************************************************/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @Date as datetime
DECLARE @CalDay as datetime
DECLARE @Counter as int
DECLARE @CurrentID int
SET @Date =  @ToDate

-- STEP 1 : Populate a temporary calendar with ALL days in the desired range.
IF OBJECT_ID('tempdb..#Calendar') IS NOT NULL DROP TABLE #Calendar
CREATE Table #Calendar 
(
CalDay datetime NOT NULL primary key
)
SET @CalDay = (SELECT dateadd(yyyy,-1,Min(isnull(LeaveOBDate,DateEmployed))) FROM Staff WHERE isnull(LeaveProfileID,0) > 0)
WHILE @CalDay < dateadd(yyyy,1,@Date) --go one year forward for future-dated leave
BEGIN
	INSERT INTO #Calendar (CalDay)
	SELECT  @CalDay
	SET @CalDay = DateAdd(d,1,@CalDay)
END
 

--STEP 2 : Get Leave Profile info
DECLARE @LeaveProfile TABLE
(
LeaveProfileID int,
CountryID int,
WorkDays varchar(20),
DaysWorkedPerWeek int,
DaysWorkedPerYear float,
HoursWorkedPerDay float,
HoursWorkedPerWeek float,
HoursWorkedPerYear float,
AnnualLeavePerYear float,
SickLeavePerYear float,
CasualLeavePerYear float,
FamilyLeavePerYear float,
StudyLeavePerYear float,
OvertimeLeavePerYear float,
SickLeaveCycleMonths int, 
SickLeaveAccrueMonths int,
SickLeaveAccrueTerms int,
CasualLeaveCycleMonths int, 
CasualLeaveAccrueMonths int,
CasualLeaveAccrueTerms int,
AnnualIncrement float,
MaxAccumMonths float,
MaxAnnualLeavePerYear float,
MaxNegativeLeavePerYear float,
MaxPublicHolidays float,
NextProfileID int,
NextProfileYears float,
FamilyLeaveAccrueMonths int,
FamilyLeaveAccrueTerms int,
StudyLeaveAccrueMonths int,
StudyLeaveAccrueTerms int
)

INSERT INTO @LeaveProfile (LeaveProfileID,CountryID,WorkDays,HoursWorkedPerDay,DaysWorkedPerWeek,SickLeavePerYear,CasualLeavePerYear,FamilyLeavePerYear,
StudyLeavePerYear,OvertimeLeavePerYear, SickLeaveCycleMonths,SickLeaveAccrueMonths,SickLeaveAccrueTerms,CasualLeaveCycleMonths,CasualLeaveAccrueMonths,CasualLeaveAccrueTerms, AnnualIncrement,MaxAccumMonths,MaxAnnualLeavePerYear,
MaxNegativeLeavePerYear,MaxPublicHolidays,NextProfileID,NextProfileYears,FamilyLeaveAccrueMonths,FamilyLeaveAccrueTerms,StudyLeaveAccrueMonths,StudyLeaveAccrueTerms)
SELECT 
LeaveDefaultID, 
CountryID,
isnull(WorkDays, '2,3,4,5,6'),
HoursPerDay,
CASE charindex(',',isnull(WorkDays, '2,3,4,5,6'),Len(isnull(WorkDays, '2,3,4,5,6'))-1)
WHEN 12 THEN 7
WHEN 10 THEN 6
WHEN 8 THEN 5
WHEN 6 THEN 4
WHEN 4 THEN 3
WHEN 2 THEN 2
WHEN 0 THEN 1
END as [DaysWorkedPerWeek],
(isnull(SickLeave,30) / isnull(SickLeaveCycleDuration,36)) * 12 as [SickLeavePerYear],
ISNULL(CasualLeave,0),
isnull(FamilyLeave,0),
isnull(StudyLeave,0),
isnull(OvertimeLeave,0),
isnull(SickLeaveCycleDuration,36),
isnull(SickLeaveAccrueMonths,0),
isnull(SickLeaveAccrueTerm,0),
12 as [CasualLeaveCycleDuration],
isnull(CasualLeaveAccrueMonths,1) as [CasualLeaveAccrueMonths],
isnull(CasualLeaveAccrueTerm,0) as [CasualLeaveAccrueTerms],
isnull(Increment,0),
isnull(MaxAccumMonths,0),
isnull(MaxDays,30),
isnull(MinDays,0),
isnull(MaxPublicHolidays,999),
isnull(NextProfileID,0),
isnull(NextProfileYears,0),
isnull(FamilyLeaveAccrueMonths,0),
isnull(FamilyLeaveAccrueTerm,1),
isnull(StudyLeaveAccrueMonths,0),
isnull(StudyLeaveAccrueTerm,1)
FROM LeaveProfileDetails

--Calculate work hours and annual Leave
UPDATE @LeaveProfile SET
DaysWorkedPerYear = L.DaysWorkedPerWeek * 52,
HoursWorkedPerWeek =  L.DaysWorkedPerWeek * LP.HoursPerDay,
HoursWorkedPerYear = L.DaysWorkedPerWeek * LP.HoursPerDay * 52 ,
AnnualLeavePerYear =CASE LP.AnnLeavePerUOM WHEN 'hour(s)' THEN CalcLeave / HoursPerDay WHEN 'day(s)' THEN CalcLeave END
					*
					CASE AnnLeaveUOM WHEN 'hours worked' THEN  (L.DaysWorkedPerWeek * 52) * HoursPerDay / CalcLeavePer WHEN 'days worked' THEN (L.DaysWorkedPerWeek * 52) WHEN 'leave cycle' THEN 1 END
FROM @LeaveProfile L
LEFT JOIN LeaveProfileDetails LP
ON L.LeaveProfileID = LP.LeaveDefaultID

--STEP 3 : Build temp table of days staff members are working
IF OBJECT_ID('tempdb..#Staff') IS NOT NULL DROP TABLE #Staff
CREATE TABLE  #Staff
(
StaffID int,
LeaveProfileID int,
DateEmployed datetime,
CalDay datetime,
IsWorkDay bit,
IsMandatoryHoliday int,
IsOptionalHoliday int,
SickLeaveCycleMonths int,
SickLeaveAccrueTerms int, 
SickLeaveAccrueMonths int,
CasualLeaveCycleMonths int,
CasualLeaveAccrueTerms int, 
CasualLeaveAccrueMonths int,
FamilyLeaveAccrueTerms int,
FamilyLeaveAccrueMonths int,
StudyLeaveAccrueTerms int,
StudyLeaveAccrueMonths int,
AnnualIncrement float,
MaxAnnualLeavePerYear float,
MaxNegativeLeavePerYear float,
MaxAccumMonths float,
AnnualCycleNo int,
AnnualCycleStart datetime,
AnnualCycleEnd datetime,
SickCycleNo int,
SickCycleStart datetime,
SickCycleEnd datetime,
[LeaveApprover1] bigint,
[LeaveApprover2] bigint,
[LeaveApprover3] bigint,
--Per Year
AnnualLeavePerYear float,
SickLeavePerYear float,
CasualLeavePerYear float,
FamilyLeavePerYear float,
StudyLeavePerYear float,
OvertimeLeavePerYear float,
--Accrued
CommissioningLeaveAccrued float,
AdoptionLeaveAccrued float,
AnnualLeaveAccrued float,
CasualLeaveAccrued float,
DiscretionaryLeaveAccrued float,
FamilyLeaveAccrued float,
InjuryLeaveAccrued float,
MaternityLeaveAccrued float,
ParentalLeaveAccrued float, 
SickLeaveAccrued float,
StudyLeaveAccrued float,
OvertimeLeaveAccrued float,
UnpaidLeaveAccrued float,
BonusLeaveAccrued float,
--Taken
CommissioningLeaveDayTaken float,
AdoptionLeaveDayTaken float,
AnnualLeaveDayTaken float,
CasualLeaveDayTaken float,
DiscretionaryLeaveDayTaken float, 
FamilyLeaveDayTaken float,
InjuryLeaveDayTaken float,
MaternityLeaveDayTaken float,
ParentalLeaveDayTaken float,
SickLeaveDayTaken float,
StudyLeaveDayTaken float,
OvertimeLeaveDayTaken float,
UnpaidLeaveDayTaken float,
BonusLeaveDayTaken float,
--Pending
CommissioningLeaveDayPending float,
AdoptionLeaveDayPending float,
AnnualLeaveDayPending float,
CasualLeaveDayPending float,
DiscretionaryLeaveDayPending float, 
FamilyLeaveDayPending float,
InjuryLeaveDayPending float,
MaternityLeaveDayPending float,
ParentalLeaveDayPending float,
SickLeaveDayPending float,
StudyLeaveDayPending float,
OvertimeLeaveDayPending float,
UnpaidLeaveDayPending float,
BonusLeaveDayPending float,
--Roll-Overs
AnnualCarryOverLeave float,
NextProfileID int,
NextProfileYears float,
HoursWorkedPerDay float,
MaxPublicHolidays float,
LeaveProfileStartDate datetime,
LeaveProfileEndDate datetime,
--Resets
CommissioningLeaveDayReset float,
AdoptionLeaveDayReset float,
AnnualLeaveDayReset float,
CasualLeaveDayReset float,
DiscretionaryLeaveDayReset float, 
FamilyLeaveDayReset float,
InjuryLeaveDayReset float,
MaternityLeaveDayReset float,
ParentalLeaveDayReset float,
SickLeaveDayReset float,
StudyLeaveDayReset float,
OvertimeLeaveDayReset float,
UnpaidLeaveDayReset float,
BonusLeaveDayReset float
)


INSERT INTO #Staff (StaffID,LeaveProfileID,DateEmployed,CalDay,IsWorkDay,IsMandatoryHoliday,IsOptionalHoliday,SickLeaveCycleMonths,SickLeaveAccrueMonths,SickLeaveAccrueTerms,CasualLeaveCycleMonths,CasualLeaveAccrueMonths,CasualLeaveAccrueTerms,FamilyLeaveAccrueMonths,FamilyLeaveAccrueTerms, StudyLeaveAccrueTerms, StudyLeaveAccrueMonths,
AnnualIncrement,MaxAnnualLeavePerYear,MaxNegativeLeavePerYear,MaxAccumMonths, AnnualLeavePerYear,SickLeavePerYear,CasualLeavePerYear,FamilyLeavePerYear,StudyLeavePerYear,OvertimeLeavePerYear,  NextProfileID,NextProfileYears,HoursWorkedPerDay,MaxPublicHolidays)
SELECT S.StaffID, S.LeaveProfileID,isnull(S.DateEmployed,getdate()), C.CalDay,
CASE WHEN (charindex(convert(varchar,datepart(dw,C.CalDay)), LP.WorkDays) > 0)  THEN 1 ELSE 0 END as [IsWorkDay],
CASE WHEN isnull(PH.IsOptional,0) = 0 AND PH.[Date] is not null THEN 1 ELSE 0 END as [IsMandatoryHoliday],
CASE WHEN isnull(PH.IsOptional,0) = 1 AND PH.[Date] is not null THEN 1 ELSE 0 END as [IsOptionalHoliday],
LP.SickLeaveCycleMonths,LP.SickLeaveAccrueMonths, LP.SickLeaveAccrueTerms ,LP.CasualLeaveCycleMonths,LP.CasualLeaveAccrueMonths, LP.CasualLeaveAccrueTerms , LP.FamilyLeaveAccrueMonths, LP.FamilyLeaveAccrueTerms, LP.StudyLeaveAccrueTerms, LP.StudyLeaveAccrueMonths, LP.AnnualIncrement,LP.MaxAnnualLeavePerYear,LP.MaxNegativeLeavePerYear,LP.MaxAccumMonths,
LP.AnnualLeavePerYear,LP.SickLeavePerYear,LP.CasualLeavePerYear,LP.FamilyLeavePerYear,LP.StudyLeavePerYear,LP.OvertimeLeavePerYear,  LP.NextProfileID, LP.NextProfileYears, LP.HoursWorkedPerDay, LP.MaxPublicHolidays
FROM Staff S
LEFT JOIN @LeaveProfile LP
ON S.LeaveProfileID = LP.LeaveProfileID
LEFT JOIN #Calendar C
ON C.CalDay  >= isnull(S.DateEmployed, GETDATE()) AND C.CalDay >= isnull(S.LeaveOBDate, '2000/01/01' )
LEFT JOIN (SELECT distinct [Date], ThisYear,CountryID, isOptional FROM PublicHoliday) PH
ON PH.CountryID = LP.CountryID  AND ((C.CalDay = PH.[Date] AND isnull(ThisYear,0) = 1) OR (month(C.Calday) = month(PH.[Date]) AND day(C.Calday) = day(PH.[Date]) AND isnull(ThisYear,0) = 0))
WHERE LP.LeaveProfileID is not null
 AND S.StaffID = @StaffID

 
UPDATE #Staff SET isWorkday = 0 where IsMandatoryHoliday = 1


-- STEP 3.1 : Mark off the roll over leave profile IDs...
DECLARE @CurrentProfileID as int
DECLARE @NextProfileID as int
SET @CurrentProfileID = 0
SET @NextProfileID = 0

WHILE @CurrentProfileID is not null
BEGIN
	SET @CurrentProfileID = (SELECT Min(LeaveProfileID) FROM @LeaveProfile where LEaveProfileID > @CurrentProfileID AND isnull(NextProfileID,0) <> 0)
	SET @NextProfileID = (SELECT Top 1 nextProfileID FROM @LeaveProfile WHERE LeaveProfileID = @CurrentProfileID )
	UPDATE #Staff 	SET
	LeaveProfileID = LP.LeaveProfileID,
	SickLeaveCycleMonths = LP.SickLeaveCycleMonths,
	CasualLeaveCycleMonths = LP.CasualLeaveCycleMonths ,
	AnnualIncrement =LP.AnnualIncrement,
	MaxAnnualLeavePerYear =LP.MaxAnnualLeavePerYear,
	MaxNegativeLeavePerYear =LP.MaxNegativeLeavePerYear,
	MaxAccumMonths =LP.MaxAccumMonths, 
	AnnualLeavePerYear =LP.AnnualLeavePerYear,
	SickLeavePerYear =LP.SickLeavePerYear,
	CasualLeavePerYear =LP.CasualLeavePerYear,
	FamilyLeavePerYear =LP.FamilyLeavePerYear,
	StudyLeavePerYear =LP.StudyLeavePerYear,
	OvertimeLeavePerYear =LP.OvertimeLeavePerYear,
	NextProfileID = LP.NextProfileID,
	NextProfileYears = LP.NextProfileYears,
	HoursWorkedPerDay = LP.HoursWorkedPerDay,
	LeaveProfileStartDate = DateAdd(month,LP.NextProfileYears * 12.00 , S.DateEmployed)
	FROM #Staff S
	CROSS JOIN (SELECT * FROM @LeaveProfile WHERE LeaveProfileID = @NextProfileID ) LP
	WHERE 
	S.LeaveProfileID = @CurrentProfileID 
	AND Calday >= DateAdd(month, S.NextProfileYears * 12.00, DateEmployed  ) 
	
END

UPDATE #Staff 
SET 
LeaveProfileEndDate = CASE WHEN isnull(NextProfileYears,0) = 0 THEN '9999/12/31' ELSE  dateAdd(yyyy,isnull(NextProfileYears,0),DateEmployed) END,
LeaveProfileStartDate = isnull(LeaveProfilestartDate, DateEmployed)


-- STEP 4 : Mark off leave days taken (exclude non-workdays and public holidays. Also includes all future dated approved leave for the next year)
UPDATE #Staff
SET
[CommissioningLeaveDayTaken] = A.[CommissioningLeaveDayTaken],
[AdoptionLeaveDayTaken] = A.AdoptionLeaveDayTaken,
[AnnualLeaveDayTaken] = A.[AnnualLeaveDayTaken],
[CasualLeaveDayTaken] = A.[CasualLeaveDayTaken],
[DiscretionaryLeaveDayTaken] = A.[DiscretionaryLeaveDayTaken],
[FamilyLeaveDayTaken] = A.[FamilyLeaveDayTaken],
[InjuryLeaveDayTaken]  = A.[InjuryLeaveDayTaken],
[MaternityLeaveDayTaken] = A.[MaternityLeaveDayTaken],
[ParentalLeaveDayTaken] = A.ParentalLeaveDayTaken,
[SickLeaveDayTaken] = A.[SickLeaveDayTaken],
[StudyLeaveDayTaken] =  A.[StudyLeaveDayTaken],
[OvertimeLeaveDayTaken] = A.[OvertimeLeaveDayTaken],
[UnpaidLeaveDayTaken] = A.[UnpaidLeaveDayTaken],
[BonusLeaveDayTaken] = A.[BonusLeaveDayTaken],
[LeaveApprover1] = A.[LeaveApprover1],
[LeaveApprover2] = A.[LeaveApprover2],
[LeaveApprover3] = A.[LeaveApprover3]
FROM #Staff S 
LEFT JOIN (	SELECT
			S.CalDay, S.StaffID,
			[AnnualLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%annual%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE  1 END  ELSE 0 END), 
			[SickLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%sick%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0  END), 
			[CasualLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%casual%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0  END), 
			[FamilyLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%family%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[StudyLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%study%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[OvertimeLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%overtime%' OR LT.LeaveType like '%In Lieu%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[InjuryLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%injury%' OR LT.LeaveType like '%IOD%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[MaternityLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%maternity%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[UnpaidLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%unpaid%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[DiscretionaryLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%discretionary%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[ParentalLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%parental%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[AdoptionLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%adoption%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[CommissioningLeaveDayTaken] = sum(CASE WHEN LT.LeaveType like '%commissioning%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[BonusLeaveDayTaken] = sum(CASE WHEN isnull(LT.isStd,0) = 0  THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			max(L.Appr1) as [LeaveApprover1],
			max(L.Appr2) as [LeaveApprover2],
			max(L.Appr3)  as [LeaveApprover3]
			FROM #Staff S
			LEFT JOIN (SELECT * FROM Leave WHERE isnull(IsGranted,0) = 1) L
			ON S.StaffID = L.UserID AND S.CalDay BETWEEN convert(varchar,L.StartDate,111) AND convert(varchar,L.EndDate,111) AND S.IsWorkday = 1
			LEFT JOIN (SELECT * FROM LeaveType) LT
			ON L.LeaveTypeID = LT.LeaveTypeID
			LEFT JOIN (SELECT * FROM LeavePeriod) LP
			ON L.PeriodTypeID = LP.LeavePeriodID
			WHERE L.LeaveID is not Null
			GROUP BY S.StaffID, S.Calday
			) A
	ON S.Calday = A.Calday AND S.StaffID = A.StaffID
WHERE A.StaffID is not null


-- STEP 4.1 : Mark off pending leave days taken (exclude non-workdays and public holidays. Also includes all future dated un-approved leave for the next year)
UPDATE #Staff
SET
[CommissioningLeaveDayPending] = A.[CommissioningLeaveDayPending],
[AdoptionLeaveDayPending] = A.[AdoptionLeaveDayPending],
[AnnualLeaveDayPending] = A.[AnnualLeaveDayPending],
[CasualLeaveDayPending] = A.[CasualLeaveDayPending],
[DiscretionaryLeaveDayPending] = A.[DiscretionaryLeaveDayPending],
[FamilyLeaveDayPending] = A.[FamilyLeaveDayPending] ,
[InjuryLeaveDayPending] = A.[InjuryLeaveDayPending],
[MaternityLeaveDayPending] =  A.[MaternityLeaveDayPending],
[ParentalLeaveDayPending] = A.[ParentalLeaveDayPending],
[SickLeaveDayPending] = A.[SickLeaveDayPending],
[StudyLeaveDayPending] = A.[StudyLeaveDayPending],
[OvertimeLeaveDayPending] = A.[OvertimeLeaveDayPending],
[UnpaidLeaveDayPending] = A.[UnpaidLeaveDayPending],
[BonusLeaveDayPending] = A.[BonusLeaveDayPending]
FROM #Staff S
LEFT JOIN(	SELECT S.CalDay, S.StaffID,
			[AnnualLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%annual%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE  1 END  ELSE 0 END), 
			[SickLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%sick%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[CasualLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%casual%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[FamilyLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%family%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[StudyLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%study%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END), 
			[OvertimeLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%overtime%' OR LT.LeaveType like '%in Lieu of%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[InjuryLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%Injury%' OR LT.LeaveType like '%IOD%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[MaternityLeaveDayPending] = sum(CASE WHEN LT.LeaveType like '%maternity%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[UnpaidLeaveDayPending] = sum( CASE WHEN LT.LeaveType like '%unpaid%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[DiscretionaryLeaveDayPending] = sum(CASE WHEN LT.LeaveType  like '%discretionary%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[ParentalLeaveDayPending] = sum(CASE WHEN LT.LeaveType  like '%parental%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[AdoptionLeaveDayPending] = sum(CASE WHEN LT.LeaveType  like '%adoption%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[CommissioningLeaveDayPending] = sum(CASE WHEN LT.LeaveType  like '%commissioning%' THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END),
			[BonusLeaveDayPending] = sum( CASE WHEN  isnull(LT.isStd,0) = 0  THEN CASE  LP.LeavePeriod WHEN 'Half Day' THEN 0.5 WHEN 'Hourly' THEN DateDiff(n,L.StartDate,L.EndDate) /60.0 / HoursWorkedPerDay  ELSE 1 END  ELSE 0 END)
			FROM #Staff S
			LEFT JOIN (SELECT * FROM Leave WHERE isnull(IsGranted,0) = 0 AND isnull(isRejected,0)=0 ) L
			ON S.StaffID = L.UserID AND S.CalDay BETWEEN convert(varchar,L.StartDate,111) AND convert(varchar,L.EndDate,111) AND S.IsWorkday = 1
			LEFT JOIN (SELECT * FROM LeaveType) LT
			ON L.LeaveTypeID = LT.LeaveTypeID
			LEFT JOIN (SELECT * FROM LeavePeriod) LP
			ON L.PeriodTypeID = LP.LeavePeriodID
			WHERE L.LeaveID is not Null
			GROUP BY S.StaffID, S.Calday
			) A
	ON S.Calday = A.CalDay and S.StaffID = A.StaffID
WHERE A.StaffID is not null

--STEP 4.2 : Calculate Optional Public Holidays with leave taken
DECLARE @OptionalHolidays TABLE
(
CalDay datetime,
StaffID int,
YearNumber int,
MaxPublicHolidays int
)

INSERT INTO @OptionalHolidays(CalDay,StaffID,YearNumber,MaxPublicHolidays)
SELECT Calday, StaffID, Year(Calday), MaxPublicHolidays
FROM #Staff
Where isOptionalHoliday= 1 AND 
isnull(AnnualLeaveDayTaken,0)+ isnull(SickLeaveDayTaken,0)+ isnull(CasualLeaveDayTaken,0) + isnull(FamilyLeaveDayTaken,0) + isnull(StudyLeaveDayTaken,0) +
isnull(OvertimeLeaveDayTaken,0) + isnull(InjuryLeaveDayTaken,0) + isnull(DiscretionaryLeaveDayTaken,0) + isnull(MaternityLeaveDayTaken,0) + 
isnull(UnpaidLeaveDayTaken,0) + isnull(AnnualLeaveDayPending,0) + isnull(SickLeaveDayPending,0) + isnull(CasualLeaveDayPending,0) + isnull(FamilyLeaveDayPending,0) +
isnull(StudyLeaveDayPending,0) + isnull(OvertimeLeaveDayPending,0) + isnull(InjuryLeaveDayPending,0) + isnull(DiscretionaryLeaveDayPending,0) + 
isnull(MaternityLeaveDayPending,0) + isnull(UnpaidLeaveDayPending,0)  + isnull(ParentalLeaveDayPending ,0)   + isnull(AdoptionLeaveDayPending ,0) + isnull(CommissioningLeaveDayPending ,0)  >0
UPDATE #Staff
SET IsWorkDay = 0
FROM #Staff S
LEFT JOIN  (
			SELECT OH.Calday, OH.StaffID, OH.YearNumber, Count(OH2.CalDay) as [TotalPriorOptionalHolidaysTaken]
			FROM @OptionalHolidays OH
			LEFT JOIN @OptionalHolidays OH2
				ON OH.StaffID = OH2.StaffID AND OH.YearNumber = OH2.YearNumber AND OH2.CalDay <= OH.Calday
			GROUP BY OH.Calday, OH.StaffID, OH.YearNumber, OH.MaxPublicHolidays
			HAVING  Count(OH2.CalDay) <= OH.MaxPublicHolidays
			) OPH
	ON S.StaffID = OPH.StaffID AND S.Calday = OPH.CalDay
WHERE OPH.CalDay is not null

--SETP 4.3 - Zero out any leave taken on non working days
UPDATE #Staff SET
AnnualLeaveDayTaken = null, SickLeaveDayTaken  = null, CasualLeaveDayTaken  = null, FamilyLeaveDayTaken  = null, StudyLeaveDayTaken  = null,
OvertimeLeaveDayTaken  = null, InjuryLeaveDayTaken = null, DiscretionaryLeaveDayTaken  = null, MaternityLeaveDayTaken  = null, 
UnpaidLeaveDayTaken  = null, AnnualLeaveDayPending  = null, SickLeaveDayPending  = null,CasualLeaveDayPending  = null, FamilyLeaveDayPending  = null,
StudyLeaveDayPending  = null, OvertimeLeaveDayPending  = null, InjuryLeaveDayPending = null, DiscretionaryLeaveDayPending  = null, 
MaternityLeaveDayPending  = null, UnpaidLeaveDayPending  = null, ParentalLeaveDayPending   = null , AdoptionLeaveDayPending   = null, CommissioningLeaveDayPending = null
WHERE isWorkDay = 0

-- STEP 5 : Workout cycle starts, ends, and numbers
UPDATE #Staff
SET AnnualCycleStart = 
CASE WHEN 
	cast(convert(varchar,Year(S.CalDay)) + '/' + convert(varchar,month(SS.CycleStart)) +'/' +convert(varchar,day(SS.CycleStart)) as datetime) > S.CalDay
THEN
	cast(convert(varchar,Year(S.CalDay) -1) + '/' + convert(varchar,month(SS.CycleStart)) +'/' +convert(varchar,day(SS.CycleStart)) as datetime)
ELSE
	cast(convert(varchar,Year(S.CalDay)) + '/' + convert(varchar,month(SS.CycleStart)) +'/' +convert(varchar,day(SS.CycleStart)) as datetime)
END
FROM #Staff S
LEFT JOIN Staff SS ON S.StaffID = SS.StaffID
WHERE Calday <= @Date

UPDATE #Staff
SET AnnualCycleEND = dateAdd(yyyy,1,AnnualCycleStart )
WHERE Calday <= @Date

UPDATE #Staff
SET 
AnnualCycleNo =  DateDiff(yyyy,[FirstStart],AnnualCycleStart) + 1,
AnnualLeavePerYear = CASE WHEN  S.AnnualLeavePerYear + isnull(AnnualIncrement,0) * DateDiff(yyyy,[FirstStart],AnnualCycleStart) > MaxAnnualLeavePerYear THEN MaxAnnualLeavePerYear ELSE S.AnnualLeavePerYear + isnull(AnnualIncrement,0) * DateDiff(yyyy,[FirstStart],AnnualCycleStart) END 
FROM #Staff S
LEFT JOIN (SELECT min(isnull(DateEmployed,CalDay)) as [FirstStart], StaffID FROM #Staff Group By StaffID) SM
ON S.StaffID = SM.StaffID
WHERE Calday <= @Date


UPDATE #Staff
SET SickCycleStart = CASE WHEN SickLeaveAccrueTerms = 2 THEN convert(varchar,year((DateEmployed))) + '/01/01' ELSE (isnull(DateEmployed,calday)) END
FROM #Staff S


UPDATE #Staff
SET SickCycleNo = floor( AnnualCycleNo * (12.00 / isnull(SickLeaveCycleMonths,12))) +1
FROM #Staff S
WHERE Calday <= @Date


UPDATE #Staff
SET SickCycleStart = DateAdd(month,(SickCycleNo - 1) * SickLeaveCycleMonths, SickCycleStart),
SickCycleEnd = DateAdd(month,(SickCycleNo) * SickLeaveCycleMonths, SickCycleStart)
WHERE CalDay <= @Date

-- STEP 6 : Calculate the leave accrued

--Annual leave accrued:
UPDATE #Staff
SET 
AnnualLeaveAccrued = AnnualLeavePerYear / 365.00,
OvertimeLeaveAccrued = OvertimeLeavePerYear / 365.00
FROM #Staff S
WHERE Calday <= @Date

--Sick leave accrues for first x months, then deposit all leave days on start of cycle thereafter
UPDATE #Staff SET 
SickLeaveAccrued = SickLeavePerYear / 365.00
FROM #Staff S
WHERE 
((S.SickLeaveAccrueTerms in (0,1) AND S.CalDay < DateAdd(M,S.SickLeaveAccrueMonths,S.DateEmployed)) OR (S.SickLeaveAccrueTerms in (2) AND S.CalDay < convert(varchar,year(S.DateEmployed)+1) +'/01/01 00:00:00'))
AND Calday <= @Date

UPDATE #Staff SET
SickLeaveAccrued = (isnull(SickLeaveAccrued,0) + isnull(SickLeavePerYear,0) * (SickLeaveCycleMonths /12.0 )) -  ((SickLeavePerYear / 365.00) * datediff(day,S.DateEmployed,DateAdd(M,S.SickLeaveAccrueMonths,S.DateEmployed)))
FROM #Staff S
WHERE S.CalDay = DateAdd(M,S.SickLeaveAccrueMonths,S.DateEmployed)
AND S.SickLeaveAccrueTerms in (0,1)
AND Calday <= @Date

UPDATE  #Staff
SET SickLeaveAccrued =  isnull(SickLeaveAccrued,0) +  isnull(SickLeavePerYear,0) * (SickLeaveCycleMonths /12.0 ) 
FROM #Staff S
WHERE SickCycleStart = Calday and Calday <> DateEmployed

--Casual leave accrues until New Year, or for first X months of employment
UPDATE #Staff 
SET CasualLeaveAccrued = CasualLeavePerYear / 365.00
FROM #Staff S
WHERE 
Calday <= @Date
AND Calday >= S.DateEmployed 
AND (
	(S.CalDay < Dateadd(month, isnull(S.CasualLeaveAccrueMonths,0) , S.DateEmployed) AND S.CasualLeaveAccrueTerms = 1 ) --< Accrue for first X months of employment
	OR
	(S.CalDay < convert(varchar,year(S.DateEmployed)+1) +'/01/01 00:00:00' AND S.CasualLeaveAccrueTerms = 2 ) --< Accrue to New Year
	)
 
UPDATE #Staff
SET CasualLeaveAccrued =   ( CasualLeavePerYear -  ((CasualLeavePerYear / 12.00) *   S.CasualLeaveAccrueMonths))
FROM #Staff S
WHERE Calday <= @Date
AND S.CasualLeaveAccrueTerms = 1
AND S.CalDay = DateAdd(Month, S.CasualLeaveAccrueMonths,S.DateEmployed) --< Accrue for first X months of employment

UPDATE #Staff
SET CasualLeaveAccrued =   CasualLeavePerYear - (Datediff(Day, S.DateEmployed, convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01') * (CasualLeavePerYear / 365.00) )
FROM #Staff S
WHERE Calday <= @Date
AND S.CasualLeaveAccrueTerms = 2
AND S.CalDay = convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01' --< Accrue to New Year


--Family leave accrues until New Year, or for first X months of employment
UPDATE #Staff 
SET FamilyLeaveAccrued = FamilyLeavePerYear / 365.00
FROM #Staff S
WHERE 
Calday <= @Date
AND Calday >= S.DateEmployed 
AND (
	(S.CalDay < Dateadd(month, isnull(S.FamilyLeaveAccrueMonths,0) , S.DateEmployed) AND S.FamilyLeaveAccrueTerms = 1 ) --< Accrue for first X months of employment
	OR
	(S.CalDay < convert(varchar,year(S.DateEmployed)+1) +'/01/01 00:00:00' AND S.FamilyLeaveAccrueTerms = 2 ) --< Accrue to New Year
	)
 
UPDATE #Staff
SET FamilyLeaveAccrued =   ( FamilyLeavePerYear -  ((FamilyLeavePerYear / 12.00) *   S.FamilyLeaveAccrueMonths))
FROM #Staff S
WHERE Calday <= @Date
AND S.FamilyLeaveAccrueTerms = 1
AND S.CalDay = DateAdd(Month, S.FamilyLeaveAccrueMonths,S.DateEmployed) --< Accrue for first X months of employment

UPDATE #Staff
SET FamilyLeaveAccrued =  FamilyLeavePerYear - (Datediff(Day, S.DateEmployed, convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01') * (FamilyLeavePerYear / 365.00) )
FROM #Staff S
WHERE Calday <= @Date
AND S.FamilyLeaveAccrueTerms = 2
AND S.CalDay = convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01' --< Accrue to New Year



--Study leave accrues until New Year, or for first X months of employment
UPDATE #Staff 
SET StudyLeaveAccrued = StudyLeavePerYear / 365.00
FROM #Staff S
WHERE 
Calday <= @Date
AND Calday >= S.DateEmployed 
AND (
	(S.CalDay < Dateadd(month, isnull(S.StudyLeaveAccrueMonths,0) , S.DateEmployed) AND S.StudyLeaveAccrueTerms = 1 ) --< Accrue for first X months of employment
	OR
	(S.CalDay < convert(varchar,year(S.DateEmployed)+1) +'/01/01 00:00:00' AND S.StudyLeaveAccrueTerms = 2 ) --< Accrue to New Year
	)
 
UPDATE #Staff
SET StudyLeaveAccrued =   ( StudyLeavePerYear -  ((StudyLeavePerYear / 12.00) *   S.StudyLeaveAccrueMonths))
FROM #Staff S
WHERE Calday <= @Date
AND S.StudyLeaveAccrueTerms = 1
AND S.CalDay = DateAdd(Month, S.StudyLeaveAccrueMonths,S.DateEmployed) --< Accrue for first X months of employment

UPDATE #Staff
SET StudyLeaveAccrued =   StudyLeavePerYear - (Datediff(Day, S.DateEmployed, convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01') * (StudyLeavePerYear / 365.00) )
FROM #Staff S
WHERE Calday <= @Date
AND S.StudyLeaveAccrueTerms = 2
AND S.CalDay = convert(varchar, Year(S.DateEmployed) +1 ) + '/01/01' --< Accrue to New Year




-- STEP 6.1 : Subtract any leave pay-outs/pay-ins made
UPDATE #Staff
SET 
[CommissioningLeaveAccrued] = isnull([CommissioningLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%commissioning%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[AdoptionLeaveAccrued] = isnull([AdoptionLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%adoption%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[AnnualLeaveAccrued] = isnull([AnnualLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%annual%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[CasualLeaveAccrued] = isnull([CasualLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%casual%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[DiscretionaryLeaveAccrued]  = isnull([DiscretionaryLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%discretion%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[FamilyLeaveAccrued] = isnull([FamilyLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%family%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[InjuryLeaveAccrued] = isnull([InjuryLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%injury%' OR LT.LeaveType like '%IOD%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[MaternityLeaveAccrued] = isnull([MaternityLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%maternity%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[ParentalLeaveAccrued] = isnull([ParentalLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%parental%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[SickLeaveAccrued] = isnull([SickLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%sick%' THEN LP.NoOfDaysPaidOut ELSE 0 END, 
[StudyLeaveAccrued] = isnull([StudyLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%study%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[OvertimeLeaveAccrued] = isnull([OvertimeLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%overtime%' OR LT.LeaveType like '%in lieu of%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[UnpaidLeaveAccrued] = isnull([UnPaidLeaveAccrued],0) - CASE WHEN LT.LeaveType Like '%unpaid%' THEN LP.NoOfDaysPaidOut ELSE 0 END,
[BonusLeaveAccrued] = isnull([BonusLeaveAccrued],0) - CASE WHEN  isnull(LT.isStd,0) = 0  THEN LP.NoOfDaysPaidOut ELSE 0 END
FROM #Staff S
LEFT JOIN (SELECT * FROM LeavePayout) LP
ON S.StaffID = LP.StaffID AND convert(varchar,S.CalDay,111) = convert(varchar,LP.PayoutDate,111)
LEFT JOIN LEaveType LT
ON LP.LeaveTypeID = LT.LeaveTypeID 
WHERE LP.LeavePayoutID is not null

-- STEP 7 : Use Opening balances and cancel out all prior accruals.
UPDATE #Staff
SET CalDay = null
FROM #Staff S
LEFT JOIN (SELECT StaffID, LEaveOBDate FROM Staff ) SS
ON S.StaffID = SS.StaffID 
WHERE CalDay < SS.LeaveOBDate

DELETE FROM #Staff where CalDay is null

UPDATE #Staff
SET 
AnnualLeaveAccrued = CASE WHEN isnull(OB.[AnnualOB],0) > 0 THEN isnull(OB.[AnnualOB],0)ELSE 0 END ,
AnnualLeaveDayTaken  = CASE WHEN isnull(OB.[AnnualOB],0) < 0 THEN - isnull(OB.[AnnualOB],0)ELSE AnnualLeaveDayTaken END ,
SickLeaveAccrued = isnull(OB.[SickOB],0) + isnull(SickLeaveAccrued,0), 
CasualLeaveAccrued = isnull(OB.[CasualOB],0) + isnull(CasualLeaveAccrued,0), 
FamilyLeaveAccrued = isnull(OB.[FamilyOB],0) ,
StudyLeaveAccrued = isnull(OB.[StudyOB],0),
OvertimeLeaveAccrued = isnull(OB.[OvertimeOB],0) ,
--non-accruing leave (comes off of the leave taken):
DiscretionaryLeaveDayTaken = - isnull(OB.[DiscretionaryOB],0),
MaternityLeaveDayTaken = - isnull(OB.[MaternityOB],0),
UnpaidLeaveDayTaken = - isnull(OB.[UnpaidOB],0),
ParentalLeaveDayTaken  = - isnull(OB.[ParentalOB],0),
AdoptionLeaveDayTaken = - isnull(OB.[AdoptionOB] ,0), 
CommissioningLeaveDayTaken = - isnull(OB.[CommissioningOB],0),
InjuryLeaveDayTaken = - isnull(OB.[InjuryOB],0) ,
BonusLeaveDayTaken = - isnull(OB.[BonusOB],0)
FROM #Staff S
LEFT JOIN (SELECT * FROM Staff ) SS
ON S.StaffID = SS.StaffID AND SS.LeaveOBDate = S.CalDay AND SS.LeaveOBDate >= S.DateEmployed
LEFT JOIN ( SELECT StaffID, 
			SUM(CASE WHEN LeaveType like '%commissioning%' THEN OpeningBalance ELSE 0 END ) as [CommissioningOB],
			SUM(CASE WHEN LeaveType like '%Adoption%' THEN OpeningBalance ELSE 0 END ) as [AdoptionOB],
			SUM(CASE WHEN LeaveType like '%Annual%' THEN OpeningBalance ELSE 0 END ) as [AnnualOB],
			SUM(CASE WHEN LeaveType like '%Casual%' THEN OpeningBalance ELSE 0 END ) as [CasualOB],
			SUM(CASE WHEN LeaveType like '%Discretionary%' THEN OpeningBalance ELSE 0 END ) as [DiscretionaryOB],
			SUM(CASE WHEN LeaveType like '%Family%' THEN OpeningBalance ELSE 0 END ) as [FamilyOB],
			SUM(CASE WHEN LeaveType like '%injury%' OR LeaveType like '%IOD%' THEN OpeningBalance ELSE 0 END ) as [InjuryOB],
			SUM(CASE WHEN LeaveType like '%Maternity%' THEN OpeningBalance ELSE 0 END ) as [MaternityOB],
			SUM(CASE WHEN LeaveType like '%Parental%' THEN OpeningBalance ELSE 0 END ) as [ParentalOB],
			SUM(CASE WHEN LeaveType like '%Sick%' THEN OpeningBalance ELSE 0 END ) as [SickOB],
			SUM(CASE WHEN LeaveType like '%Study%' THEN OpeningBalance ELSE 0 END ) as [StudyOB],
			SUM(CASE WHEN LeaveType like '%Overtime%' OR LeaveType like '%in lieu of%' THEN OpeningBalance ELSE 0 END ) as [OvertimeOB],
			SUM(CASE WHEN LeaveType like '%Unpaid%' THEN OpeningBalance ELSE 0 END ) as [UnpaidOB],
			SUM(CASE WHEN isnull(LT.IsStd,0) = 0  THEN OpeningBalance ELSE 0 END ) as [BonusOB]
			FROM LeaveOpeningBalance LOB LEFT JOIN LeaveType LT ON LOB.LeaveTypeID = LT.LeaveTypeID 
			WHERE OpeningBalance is not null
			GROUP BY StaffID
			) OB
ON SS.StaffID = OB.StaffID
WHERE SS.LeaveOBDate = S.CalDay


-- STEP 8 : Adjust and reset accruals based on leave taken for the cycle, as well as expiry date

--Sick Leave accrual reset
UPDATE  #Staff 
SET  SickLeaveAccrued = [PreviousSickLeavePerCycle]- [PreviousAccrued]
FROM #Staff S
LEFT JOIN (SELECT StaffID, sickCycleNo, sum(isnull(SickLeaveAccrued,0))  as [PreviousAccrued], (SickLeavePerYear * (isnull(SickLeaveCycleMonths,0) /12)) as [PreviousSickLeavePerCycle]  FROM #Staff GROUP BY  sickCycleNo, StaffID,(SickLeavePerYear * (isnull(SickLeaveCycleMonths,0) /12)) ) SR
ON S.StaffID = SR.StaffID  AND S.sickCycleNo -1 = SR.sickCycleNo 
WHERE SR.StaffID is not null 
AND S.Calday = S.SickCycleStart 

--Sick Leave taken reset
UPDATE #Staff 
SET SickLeaveDayTaken =  - isnull(SS.[DaysTaken],0) + isnull(SickLeaveDayTaken,0),
SickLeaveDayReset =  isnull(SickLeaveDayTaken,0)
FROM #Staff S
LEFT JOIN (SELECT StaffID, SickCycleNo, Max(SickCycleEnd) as [SickCycleEnd], sum(isnull(SickLeaveDayTaken,0)) As [DaysTaken] FROM #Staff where Calday <= @Date  Group By StaffID,SickCycleNo) SS
ON S.StaffID  = SS.StaffID 
AND S.Calday =SS.SickCycleEnd
AND S.SickCycleEnd is not null
WHERE SS.StaffID is not null


--Casual, study, and family Leave accrual reset
UPDATE #Staff SET 
CasualLeaveAccrued =	- isnull(SS.[DaysAccruedInCycleCasual] ,0)  --< Remove accrued leave
						+ (isnull(SPrev.[LastCyclesAllotmentCasual],0) - isnull(SPrevPrev.[LastCyclesAllotmentCasual],0)), --< Add the difference between the previous cycles leave allotment
StudyLeaveAccrued  =	- isnull(SS.[DaysAccruedInCycleStudy] ,0)  --< Remove accrued leave
						+ (isnull(SPrev.[LastCyclesAllotmentStudy],0) - isnull(SPrevPrev.[LastCyclesAllotmentStudy],0)), --< Add the difference between the previous cycles leave allotment
FamilyLeaveAccrued =	- isnull(SS.[DaysAccruedInCycleFamily] ,0)  --< Remove accrued leave
						+ (isnull(SPrev.[LastCyclesAllotmentFamily],0) - isnull(SPrevPrev.[LastCyclesAllotmentFamily],0)) --< Add the difference between the previous cycles leave allotment
FROM #Staff S
LEFT JOIN (SELECT StaffID, AnnualCycleNo, max(CalDay) as [LastDayInCycle], sum(isnull(CasualLeaveAccrued,0)) As [DaysAccruedInCycleCasual], sum(isnull(StudyLeaveAccrued,0)) As [DaysAccruedInCycleStudy], sum(isnull(FamilyLeaveAccrued,0)) As [DaysAccruedInCycleFamily]  FROM #Staff Group By StaffID,AnnualCycleNo  ) SS
	ON S.StaffID  = SS.StaffID AND S.CalDay =  dateadd(day,1,SS.LastDayInCycle)
LEFT JOIN (SELECT  StaffID, AnnualcycleNo, max(CalDay) as [LastDayInCycle], Max(CasualLeavePerYear) as [LastCyclesAllotmentCasual], Max(StudyLeavePerYear) as [LastCyclesAllotmentStudy], Max(FamilyLeavePerYear) as [LastCyclesAllotmentFamily] FROM #Staff Group By StaffID,AnnualCycleNo  ) SPrev
	ON S.StaffID = SPrev.StaffID AND S.CalDay =  dateadd(day,1,DateAdd(year, 0 ,SPrev.LastDayInCycle))
LEFT JOIN (SELECT  StaffID, AnnualcycleNo, max(CalDay) as [LastDayInCycle], Max(CasualLeavePerYear) as [LastCyclesAllotmentCasual], Max(StudyLeavePerYear) as [LastCyclesAllotmentStudy], Max(FamilyLeavePerYear) as [LastCyclesAllotmentFamily] FROM #Staff Group By StaffID,AnnualCycleNo  ) SPrevPrev
	ON S.StaffID = SPrev.StaffID AND S.CalDay =  dateadd(day,1,dateadd(year, 1,SPrevPrev.LastDayInCycle))
WHERE SS.StaffID is not null
AND S.Calday <= @Date 

--Casual Leave taken reset
UPDATE #Staff SET 
CasualLeaveDayTaken =  - isnull(SS.[DaysTaken],0) + isnull(CasualLeaveDayTaken,0),
CasualLeaveDayReset = isnull(CasualLeaveDayTaken,0)
FROM #Staff S
LEFT JOIN (SELECT StaffID, year(calday) +1  as [YearCalDay], sum(isnull(CasualLeaveDayTaken,0)) As [DaysTaken] FROM #Staff Group By StaffID, year(calday)+1) SS
ON S.StaffID  = SS.StaffID 
AND ((year(Calday) = SS.[YearCalDay] AND month(CalDay) =1 AND day(calday) =1) )
WHERE SS.StaffID is not null
AND S.Calday <= @Date 

--Study Leave taken reset
UPDATE #Staff SET 
StudyLeaveDayTaken =  - isnull(SS.[DaysTaken],0) + isnull(StudyLeaveDayTaken,0),
StudyLeaveDayReset = isnull(StudyLeaveDayTaken,0)
FROM #Staff S
LEFT JOIN (SELECT StaffID,AnnualCycleNo, Max(AnnualCycleEnd) as [AnnualCycleEnd], sum(isnull(StudyLeaveDayTaken,0)) As [DaysTaken] FROM #Staff Group By StaffID,AnnualCycleNo ) SS
ON S.StaffID  = SS.StaffID 
AND S.Calday = SS.AnnualCycleEnd
WHERE SS.StaffID is not null
AND S.Calday <= @Date 

--Family Leave taken reset
UPDATE #Staff
SET FamilyLeaveDayTaken =  - isnull(SS.[DaysTaken],0) + isnull(FamilyLeaveDayTaken,0),
FamilyLEaveDayReset = isnull(FamilyLeaveDayTaken,0)
FROM #Staff S
LEFT JOIN (SELECT StaffID, AnnualCycleNo, Max(AnnualCycleEnd) as [AnnualCycleEnd], sum(isnull(FamilyLeaveDayTaken,0)) As [DaysTaken] FROM #Staff where Calday <= @Date Group By StaffID,AnnualCycleNo) SS
ON S.StaffID  = SS.StaffID AND S.Calday = SS.AnnualCycleEnd
WHERE SS.StaffID is not null
AND S.Calday <= @Date 

-- STEP 9 : Annual Leave Carry Over (This works out how much leave was used in a previous cycle's expiry window...)
IF OBJECT_ID('tempdb..#CarryOver') IS NOT NULL DROP TABLE #CarryOver
CREATE TABLE #CarryOver 
(
ID Int Identity (1,1) Primary Key,
StaffID Int,
AnnualCycleNo Int,
AnnualCycleStart datetime,
AnnualCycleEnd datetime,
OriginalAnnualCycleStart datetime,
OriginalAnnualCycleEnd datetime,
ExpiryDate datetime,
AccruedLeave decimal(18,8),
LeaveTaken decimal(18,8),
LeaveTakenInExpiryWindow decimal(18,8),
LeaveCarriedOver decimal(18,8),
LeaveCarriedOverToExpire decimal(18,8)
)


INSERT INTO #CarryOver (StaffID,AnnualCycleNo,AnnualCycleStart,AnnualCycleEnd,ExpiryDate,AccruedLeave,LeaveTaken )
SELECT StaffID, AnnualCycleNo,AnnualCycleStart,AnnualCycleEnd,DateAdd(m, MaxAccumMonths,AnnualCycleEnd) as [ExpiryDate], Sum(isnull(AnnualLeaveAccrued,0)) ,
sum(isnull(AnnualLeaveDayTaken ,0))  as [LeaveTaken]
FROM #Staff where Calday <= @Date 
GROUP BY StaffID,AnnualCycleNo,AnnualCycleStart,AnnualCycleEnd,MaxAccumMonths


SET @CurrentID = 0
WHILE @CurrentID < (SELECT Max(ID) FROM #CarryOver)
BEGIN
	SET @CurrentID = @CurrentID + 1
	UPDATE #CarryOver
	SET LeaveTakenInExpiryWindow = S.LeaveTakenInExpiryWindow
	FROM #CarryOver CO
	LEFT JOIN (SELECT S.StaffID, sum( isnull(AnnualLeaveDayTaken,0 )) as [LeaveTakenInExpiryWindow]
			   FROM #Staff S
			   LEFT JOIN #CarryOver CO
			   ON S.Staffid = co.StaffID AND S.CalDay between Co.AnnualCycleEnd and CO.ExpiryDate   
			   where s.AnnualLeaveDayTaken is not null
			   and Co.ID = @CurrentID
			   Group by S.StaffID 
			   ) S
	ON S.StaffID = CO.StaffID 
	where Co.ID = @CurrentID


	UPDATE #CarryOver
	SET LeaveCarriedOver = isnull(AccruedLeave,0) - isnull(LeaveTaken,0) +
		CASE WHEN isnull(COOO.LeaveCarriedOver,0) >= isnull(COOO.LeaveTakenInExpiryWindow,0) THEN isnull(COOO.LeaveTakenInExpiryWindow,0)  ELSE isnull(COOO.LeaveCarriedOver,0) END
	FROM #CarryOver CO
	LEFT JOIN (SELECT MAx(ID) as [ID], StaffID FROM #CarryOver  WHERE ID < @CurrentID GROUP BY StaffID) COO
	ON CO.StaffID = COO.StaffID
	LEFT JOIN (SELECT ID,StaffID, LeaveTakenInExpiryWindow, LeaveCarriedOver  FROM #CarryOver ) COOO
	ON COO.ID = COOO.ID
	WHERE CO.ID = @CurrentID
	
END

UPDATE #CarryOver 
SET LeaveCarriedOverToExpire = CASE WHEN isnull(LeaveCarriedOver,0) >= isnull(LeaveTakenInExpiryWindow,0) THEN -isnull(LeaveCarriedOver,0) +  isnull(LeaveTakenInExpiryWindow,0)  ELSE isnull(LeaveTakenInExpiryWindow,0) END

UPDATE #CarryOver 
SET LeaveCarriedOverToExpire = 0 WHERE isnull(LeaveCarriedOver,0) <0



--Carry over Annual Leave remainging from previous cycle
UPDATE #Staff
SET AnnualCarryOverLeave = LeaveCarriedOverToExpire
FROM #Staff S
LEFT JOIN (SELECT * FROM  #CarryOver where LeaveTaken is not null) CO
ON S.StaffID = CO.StaffID AND S.CalDay = dateadd(month,isnull(MaxAccumMonths,0),CO.AnnualCycleEnd)
WHERE CO.ID is not null 
and Calday <= @Date 
AND LeaveCarriedOverToExpire < 0


--Expire Annual Leave Taken (Zeros out leave taken at the end of the leave cycle so that next leave cycle doesn't show any leave taken)
UPDATE #Staff 
SET AnnualLeaveDayTaken =  - isnull(SS.[DaysTaken],0) + isnull(AnnualLeaveDayTaken,0),
AnnualLeaveDayReset = isnull([DaysAccrued],0)
FROM #Staff S
LEFT JOIN (SELECT StaffID, AnnualCycleNo, Max(AnnualCycleEnd) as [AnnualCycleEnd], sum(isnull(AnnualLeaveDayTaken,0)) As [DaysTaken], sum(isnull(AnnualLeaveAccrued ,0) - isnull(AnnualLeaveDayTaken,0)) as [DaysAccrued] FROM #Staff where Calday <= @Date Group By StaffID,AnnualCycleNo) SS
ON S.StaffID  = SS.StaffID AND S.Calday = SS.AnnualCycleEnd
WHERE SS.StaffID is not null
and Calday <= @Date 


--Expire Annual Leave Accrued (subtracts the sum of all accrued leave at the end of every leave cycle)
UPDATE #Staff 
SET AnnualLeaveAccrued =  - isnull(SS.[AnnualLeaveAccrued],0) + isnull(S.AnnualLeaveAccrued,0)
FROM #Staff S
LEFT JOIN (SELECT StaffID, AnnualCycleNo, Max(AnnualCycleEnd) as [AnnualCycleEnd], sum(isnull(AnnualLeaveAccrued,0)) As [AnnualLeaveAccrued] FROM #Staff where Calday <= @Date  Group By StaffID,AnnualCycleNo) SS
ON S.StaffID  = SS.StaffID AND S.Calday = SS.AnnualCycleEnd
WHERE SS.StaffID is not null
and Calday <= @Date 


--Expire everything after employee terminated
UPDATE #Staff SET
--Pending
[CommissioningLeaveDayPending] = null,
[AdoptionLeaveDayPending] = null,
[AnnualLeaveDayPending] = null,
[CasualLeaveDayPending] = null,
[DiscretionaryLeaveDayPending] =null,
[FamilyLeaveDayPending] = null,
[InjuryLeaveDayPending] =null,
[MaternityLeaveDayPending] = null,
[ParentalLeaveDayPending] = null,
[SickLeaveDayPending] = null,
[StudyLeaveDayPending] = null,
[OvertimeLeaveDayPending] =null,
[UnpaidLeaveDayPending] = null,
[BonusLeaveDayPending] =null,
--Taken
[CommissioningLeaveDayTaken] = null,
[AdoptionLeaveDayTaken] = null,
[AnnualLeaveDayTaken] = null,
[CasualLeaveDayTaken] = null,
[DiscretionaryLeaveDayTaken] = null,
[FamilyLeaveDayTaken] = null,
[InjuryLeaveDayTaken] = null,
[MaternityLeaveDayTaken] = null,
[ParentalLeaveDayTaken] = null,
[SickLeaveDayTaken] = null,
[StudyLeaveDayTaken] = null,
[OvertimeLeaveDayTaken] = null,
[UnpaidLeaveDayTaken] = null,
[BonusLeaveDayTaken] =null,
--Accrued
[CommissioningLeaveAccrued] = null,
[AdoptionLeaveAccrued] = null,
[AnnualLeaveAccrued] = null,
[CasualLeaveAccrued] = null,
[DiscretionaryLeaveAccrued] = null,
[FamilyLeaveAccrued] = null,
[InjuryLeaveAccrued] = null,
[MaternityLeaveAccrued] = null,
[ParentalLeaveAccrued] = null,
[SickLeaveAccrued] = null,
[StudyLeaveAccrued] = null,
[OvertimeLeaveAccrued] = null,
[UnpaidLeaveAccrued] = null,
[BonusLeaveAccrued] =null
FROM #Staff S
LEFT JOIN (SELECT StaffID,TerminationDate From Staff where isnull(isactive,0) = 0) SS
ON S.StaffID = SS.StaffID AND S.Calday > SS.TerminationDate
WHERE SS.StaffID is not null

/************************************************************************************/
--STEP 10 - FINAL REPORT!!! 

--cv_Leave_Calculation_Statement_RPT



DECLARE @CycleStartDate as datetime
SET @CycleStartDate = @DateFrom


DECLARE @Statement Table
(
id int Identity(1,1),
[Description] varchar(1000),
[Date] datetime,
[Leave Accrued] decimal(18,8),
[Leave Remaining] decimal(18,8),
[Approver] varchar(1000)
)

INSERT INTO @Statement ([Description],[Date],[Leave Accrued],[Leave Remaining],[Approver])
SELECT 
[Description],
[Date], 
CASE 
	WHEN @LeaveType like '%annual%' THEN Round([Annual Leave Accrued],8)
	WHEN @LeaveType like '%sick%' THEN Round([Sick Leave Accrued],8)
	WHEN @LeaveType like '%casual%' THEN Round([Casual Leave Accrued],8)
	WHEN @LeaveType like '%family%' THEN Round([Family Leave Accrued],8)
	WHEN @LeaveType like '%study%' THEN Round([Study Leave Accrued],8)
	WHEN @LeaveType like '%discretion%' THEN Round([Discretionary Leave Accrued],8)
	WHEN @LeaveType like '%ternity%' THEN Round([Maternity Leave Accrued],8)
	WHEN @LeaveType like '%unpaid%' THEN Round([Unpaid Leave Accrued],8)
	WHEN @LeaveType like '%overtime%' THEN Round([Overtime Leave Accrued],8)
	WHEN @LeaveType like '%injury%' THEN Round([Injury Leave Accrued],8)
	WHEN @LeaveType IN (SELECT LeaveType FROM LeaveType WHERE isnull(isStd,0) = 0) THEN Round([Bonus Leave Accrued],8) 
END as [Leave Accrued],
CASE 
	WHEN @LeaveType like '%annual%' THEN Round([Annual Leave Remaining],8)
	WHEN @LeaveType like '%sick%' THEN Round([Sick Leave Remaining],8)
	WHEN @LeaveType like '%casual%' THEN Round([Casual Leave Remaining],8)
	WHEN @LeaveType like '%family%' THEN Round([Family Leave Remaining],8)
	WHEN @LeaveType like '%study%' THEN Round([Study Leave Remaining],8)
	WHEN @LeaveType like '%discretion%' THEN Round([Discretionary Leave Remaining],8)
	WHEN @LeaveType like '%ternity%' THEN Round([Maternity Leave Remaining],8)
	WHEN @LeaveType like '%unpaid%' THEN Round([Unpaid Leave Remaining],8)
	WHEN @LeaveType like '%overtime%' THEN Round([Overtime Leave Remaining],8)
	WHEN @LeaveType like '%injury%' THEN Round([Injury Leave Remaining],8)
	WHEN @LeaveType IN (SELECT LeaveType FROM LeaveType WHERE isnull(isStd,0) = 0) THEN Round([Bonus Leave Remaining],8) 
END as [Leave Remaining],
[Approver]
FROM 
(
	--Get the opening balance values
	SELECT 
	'Balance as at ' + convert(varchar,@CycleStartDate,111) as [Description],
	convert(varchar,@CycleStartDate,111) as [Date],
	Round(Sum(isnull(AnnualLeaveAccrued,0)) + Sum(isnull(AnnualCarryOverLeave,0)) - Sum(isnull(S.AnnualLeaveDayTaken,0)) + Sum(isnull(AnnualLeaveDayReset,0)),8)  as [Annual Leave Accrued],
	Round(Sum(isnull(AnnualLeaveAccrued,0)) + Sum(isnull(AnnualCarryOverLeave,0)) - Sum(isnull(S.AnnualLeaveDayTaken,0)) + Sum(isnull(AnnualLeaveDayReset,0)),8)  as [Annual Leave Remaining],
	Round(Sum(isnull(SickLeaveAccrued,0)) - Sum(isnull(S.SickLeaveDayTaken,0)),8)  as [Sick Leave Accrued],
	Round(Sum(isnull(SickLeaveAccrued,0)) - Sum(isnull(S.SickLeaveDayTaken,0)),8)  as [Sick Leave Remaining],
	Round(Sum(isnull(CasualLeaveAccrued,0)) - Sum(isnull(S.CasualLeaveDayTaken,0)),8)  as [Casual Leave Accrued],
	Round(Sum(isnull(CasualLeaveAccrued,0)) - Sum(isnull(S.CasualLeaveDayTaken,0)),8)  as [Casual Leave Remaining],
	Round(Sum(isnull(FamilyLeaveAccrued,0)) - Sum(isnull(S.FamilyLeaveDayTaken,0)),8)  as [Family Leave Accrued],
	Round(Sum(isnull(FamilyLeaveAccrued,0)) - Sum(isnull(S.FamilyLeaveDayTaken,0)),8)  as [Family Leave Remaining],
	Round(Sum(isnull(StudyLeaveAccrued,0)) - Sum(isnull(S.StudyLeaveDayTaken,0)),8)  as [Study Leave Accrued],
	Round(Sum(isnull(StudyLeaveAccrued,0)) - Sum(isnull(S.StudyLeaveDayTaken,0)),8)  as [Study Leave Remaining],
	Round(Sum(0) - Sum(isnull(S.DiscretionaryLeaveDayTaken,0)),8)  as [Discretionary Leave Accrued],
	Round(Sum(0) - Sum(isnull(S.DiscretionaryLeaveDayTaken,0)),8)  as [Discretionary Leave Remaining],
	Round(Sum(0) - Sum(isnull(S.MaternityLeaveDayTaken,0)),8)  as [Maternity Leave Accrued],
	Round(Sum(0) - Sum(isnull(S.MaternityLeaveDayTaken,0)),8)  as [Maternity Leave Remaining],
	Round(Sum(0) - Sum(isnull(S.UnpaidLeaveDayTaken,0)),8)  as [Unpaid Leave Accrued],
	Round(Sum(0) - Sum(isnull(S.UnpaidLeaveDayTaken,0)),8)  as [Unpaid Leave Remaining],
	Round(Sum(isnull(OvertimeLeaveAccrued,0)) - Sum(isnull(S.OvertimeLeaveDayTaken,0)),8)  as [Overtime Leave Accrued],
	Round(Sum(isnull(OvertimeLeaveAccrued,0)) - Sum(isnull(S.OvertimeLeaveDayTaken,0)),8)  as [Overtime Leave Remaining],
	Round(Sum(isnull(InjuryLeaveAccrued,0)) - Sum(isnull(S.InjuryLeaveDayTaken,0)),8)  as [Injury Leave Accrued],
	Round(Sum(isnull(InjuryLeaveAccrued,0)) - Sum(isnull(S.InjuryLeaveDayTaken,0)),8)  as [Injury Leave Remaining],
	Round(Sum(isnull(BonusLeaveAccrued,0)) - Sum(isnull(S.BonusLeaveDayTaken,0)),8)  as [Bonus Leave Accrued],
	Round(Sum(isnull(BonusLeaveAccrued,0)) - Sum(isnull(S.BonusLeaveDayTaken,0)),8)  as [Bonus Leave Remaining],
	'' AS [Approver], 1 as [Rank]
	FROM #Staff S
	WHERE S.StaffID IN (@StaffID)
	AND CalDay <= @CycleStartDate

	UNION ALL

	--Get the leave accrued at the end of each month since the opening balance day
	SELECT 
	S.[Description],
	Convert(varchar,convert(datetime,convert(varchar,S.[CalYear]) +'/'+  convert(varchar,S.[CalMonth])+'/'+ convert(varchar,S.[CalD])),111),
	/*Accurate to the day:*/  S.[Annual Leave Accrued],
	/*Averaged per month:*/	--(S.[Annual Leave Accrued] / [CalD]) * 30.41667, 
	0 as [Annual Leave Remaining],
	S.[Sick Leave Accrued],
	0 as [Sick Leave Remaining],
	S.[Casual Leave Accrued],
	0 as [Casual Leave Remaining],
	S.[Family Leave Accrued],
	0 as [Family Leave Remaining],
	S.[Study Leave Accrued],
	0 as [Study Leave Remaining],
	0 as [Discretionary Leave Accrued],
	0 as [Discretionary Leave Remaining],
	0 as [Maternity Leave Accrued],
	0 as [Maternity Leave Remaining],
	0 as [Unpaid Leave Accrued],
	0 as [Unpaid Leave Remaining],
	S.[Overtime Leave Accrued],
	0 as [Overtime Leave Remaining],
	S.[Injury Leave Accrued],
	0 as [Injury Leave Remaining],
	S.[Bonus Leave Accrued],
	0 as [Bonus Leave Remaining],
	'' as [Approver],
	2 as [Rank]
	FROM 
	(
		SELECT 
		--Only for Annual, Sick, Casual, and Family leave types
		S.StaffID,'Leave Accrued' as [Description],
		year(S.Calday) as [CalYear] , month(S.Calday) as [CalMonth], max(Day(S.calday)) as [CalD],
		Sum(isnull(S.AnnualLeaveAccrued,0)  + CASE WHEN isnull(S.AnnualLeaveDayReset ,0) <> 0 THEN - isnull(S.AnnualLeavedayTaken,0) + isnull(S.AnnualLeaveDayReset ,0) ELSE 0 END)   as [Annual Leave Accrued],
		CASE WHEN dateadd(month, isnull(S.SickLeaveAccrueMonths,0 ), S.DateEmployed) > max( Calday)	THEN Sum(isnull(S.SickLeaveAccrued,0))		ELSE 0 END  as [Sick Leave Accrued],
		Sum(isnull(S.CasualLeaveAccrued,0))  as [Casual Leave Accrued],
		Sum(isnull(S.StudyLeaveAccrued,0))  as [Study Leave Accrued],
		Sum(isnull(S.FamilyLeaveAccrued,0))  as [Family Leave Accrued],
		0  as [Overtime Leave Accrued],
		0  as [Injury Leave Accrued],
		0  as [Bonus Leave Accrued]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay > @CycleStartDate
		GROUP BY S.StaffID,year(S.Calday),month(S.Calday),S.SickLeaveAccrueMonths,S.DateEmployed
		
		
		UNION ALL

		SELECT 
		--For all other leave types
		S.StaffID,'Leave Accrued' as [Description],
		year(S.Calday) as [CalYear] , month(S.Calday) as [CalMonth], max(Day(S.calday)) as [CalD],
		0  as [Annual Leave Accrued],
		CASE WHEN dateadd(month, isnull(S.SickLeaveAccrueMonths,0 ), S.DateEmployed) <= S.Calday
		THEN Sum(isnull(S.SickLeaveAccrued,0))
		ELSE 0 END  as [Sick Leave Accrued],
		0 as [Casual Leave Accrued],
		0 as [Study Leave Accrued],
		0 as [Family Leave Accrued],
		Sum(isnull(S.OvertimeLeaveAccrued,0))  as [Overtime Leave Accrued],
		Sum(isnull(S.InjuryLeaveAccrued,0))  as [Injury Leave Accrued],
		Sum(isnull(S.BonusLeaveAccrued,0))  as [Bonus Leave Accrued]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay > @CycleStartDate
		GROUP BY S.StaffID,year(S.Calday),month(S.Calday), Day(S.calday),S.SickLeaveAccrueMonths, S.DateEmployed,S.Calday
		HAVING Sum(isnull(S.CasualLeaveAccrued,0)) + Sum(isnull(S.SickLeaveAccrued,0)) +	Sum(isnull(S.StudyLeaveAccrued,0))+	Sum(isnull(S.FamilyLeaveAccrued,0))  +	Sum(isnull(S.OvertimeLeaveAccrued,0))  +	Sum(isnull(S.InjuryLeaveAccrued,0))  +	Sum(isnull(S.BonusLeaveAccrued,0)) > 0
		
		
	) S
	Group by S.CalYear, S.CalMonth, S.CalD, S.[Annual Leave Accrued], S.[Sick Leave Accrued],S.[Casual Leave Accrued],S.[Family Leave Accrued],S.[Study Leave Accrued],S.[Overtime Leave Accrued],S.[Injury Leave Accrued], S.[Description],S.[Bonus Leave Accrued] 


	UNION ALL

	--Get the Leave days taken
	SELECT 
	[Description],
	Convert(varchar,S.Calday,111),
	- S.[Annual Leave Taken], 
	0 as [Annual Leave Remaining],
	- S.[Sick Leave Taken],
	0 as [Sick Leave Remaining],
	- S.[Casual Leave Taken],
	0 as [Casual Leave Remaining],
	- S.[Family Leave Taken],
	0 as [Family Leave Remaining],
	- S.[Study Leave Taken],
	0 as [Study Leave Remaining],
	- S.[Discretionary Leave Taken],
	0 as [Discretionary Leave Remaining],
	- S.[Maternity Leave Taken],
	0 as [Maternity Leave Remaining],
	- S.[Unpaid Leave Taken],
	0 as [Unpaid Leave Remaining],
	- S.[Overtime Leave Taken],
	0 as [Overtime Leave Remaining],
	- S.[Injury Leave Taken],
	0 as [Injury Leave Remaining],
	- S.[Bonus Leave Taken],
	0 as [Bonus Leave Remaining],
	SAP1.Approver,
	2 as [Rank]
	FROM 
	(
		SELECT 
		S.StaffID,
		S.CalDay,
		'Leave Day Taken' as [Description],
		Sum(CASE WHEN isnull(S.AnnualLeaveDayTaken,0) < 0 THEN 0 ELSE isnull(S.AnnualLeaveDayTaken,0) END)  as [Annual Leave Taken],
		Sum(isnull(S.SickLeaveDayTaken,0))  as [Sick Leave Taken],
		Sum(isnull(S.CasualLeaveDayTaken,0))  as [Casual Leave Taken],
		Sum(isnull(S.StudyLeaveDayTaken,0))  as [Study Leave Taken],
		Sum(isnull(S.FamilyLeaveDayTaken,0))  as [Family Leave Taken],
		Sum(isnull(S.DiscretionaryLeaveDayTaken,0))  as [Discretionary Leave Taken],
		Sum(isnull(S.MaternityLeaveDayTaken,0))  as [Maternity Leave Taken],
		Sum(isnull(S.UnpaidLeaveDayTaken,0))  as [Unpaid Leave Taken],
		Sum(isnull(S.OvertimeLeaveDayTaken,0))  as [Overtime Leave Taken],
		Sum(isnull(S.InjuryLeaveDayTaken,0))  as [Injury Leave Taken],
		Sum(isnull(S.BonusLeaveDayTaken,0))  as [Bonus Leave Taken],
		Max(LeaveApprover1) as [LeaveApprover1],
		Max(LeaveApprover2) as [LeaveApprover2],
		Max(LeaveApprover3) as [LeaveApprover3]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND (isnull(S.AnnualLeaveDayTaken,0) + isnull(S.SickLeaveDayTaken,0)  + isnull(S.CasualLeaveDayTaken,0) + isnull(S.StudyLeaveDayTaken,0)+ isnull(S.FamilyLeaveDayTaken,0) + isnull(S.DiscretionaryLeaveDayTaken,0)+ isnull(S.MaternityLeaveDayTaken,0) + isnull(S.UnpaidLeaveDayTaken,0) + isnull(S.OvertimeLeaveDayTaken,0)  + isnull(S.BonusLeaveDayTaken,0) <> 0  )
		GROUP BY S.StaffID,S.CalDay
		
		UNION ALL
		
		SELECT 
		S.StaffID,
		S.CalDay,
		'Leave Day Pending' as [Description],
		Sum(isnull(S.AnnualLeaveDayPending,0))  as [Annual Leave Taken],
		Sum(isnull(S.SickLeaveDayPending,0))  as [Sick Leave Taken],
		Sum(isnull(S.CasualLeaveDayPending,0))  as [Casual Leave Taken],
		Sum(isnull(S.StudyLeaveDayPending,0))  as [Study Leave Taken],
		Sum(isnull(S.FamilyLeaveDayPending,0))  as [Family Leave Taken],
		Sum(isnull(S.DiscretionaryLeaveDayPending,0))  as [Discretionary Leave Taken],
		Sum(isnull(S.MaternityLeaveDayPending,0))  as [Maternity Leave Taken],
		Sum(isnull(S.UnpaidLeaveDayPending,0))  as [Unpaid Leave Taken],
		Sum(isnull(S.OvertimeLeaveDayPending,0))  as [Overtime Leave Taken],
		Sum(isnull(S.InjuryLeaveDayPending,0))  as [Injury Leave Taken],
		Sum(isnull(S.BonusLeaveDayPending,0))  as [Bonus Leave Taken],
		null,null,null
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND (isnull(S.AnnualLeaveDayPending,0) + isnull(S.SickLeaveDayPending,0)+ isnull(S.CasualLeaveDayPending,0) + isnull(S.StudyLeaveDayPending,0)+ isnull(S.FamilyLeaveDayPending,0) + isnull(S.DiscretionaryLeaveDayPending,0)+ isnull(S.MaternityLeaveDayPending,0) + isnull(S.UnpaidLeaveDayPending,0) + isnull(S.OvertimeLeaveDayPending,0) + isnull(S.BonusLeaveDayPending,0) <> 0  )
		GROUP BY S.StaffID,S.CalDay

		UNION ALL
		
		SELECT 
		S.StaffID,
		S.CalDay,
		'Leave Expired' as [Description],
		Sum(-isnull(S.AnnualCarryOverLeave,0))  as [Annual Leave Taken],
		0  as [Sick Leave Taken],
		0  as [Casual Leave Taken],
		0  as [Study Leave Taken],
		0  as [Family Leave Taken],
		0  as [Discretionary Leave Taken],
		0 as [Maternity Leave Taken],
		0 as [Unpaid Leave Taken],
		0  as [Overtime Leave Taken],
		0  as [Injury Leave Taken],
		0  as [Bonus Leave Taken],
		null,null,null
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND isnull(S.AnnualCarryOverLeave,0)< 0
		GROUP BY S.StaffID,S.CalDay
		
	) S
	LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(SurName,'') as [Approver], StaffID FROM Staff) SAP1
		ON S.LeaveApprover1  = SAP1.StaffID
	Group by S.CalDay, S.[Annual Leave Taken], SAP1.Approver, S.[Sick Leave Taken],S.[Casual Leave Taken], S.[Family Leave Taken], S.[Study Leave Taken], S.[Discretionary Leave Taken], S.[Maternity Leave Taken], S.[Unpaid Leave Taken], S.[Overtime Leave Taken],S.[Injury Leave Taken],S.[Bonus Leave Taken], S.[Description]
	
	UNION ALL
	
	SELECT isnull(Firstname,'') + ' ' + isnull(SurName,'') , null as [Date], null, null,null, null, null,null, null, null, null, null, null, null, null, null, null, null, null, null,null, null, null ,null,null,0
	FROM Staff
	WHERE StaffID IN (@StaffID)
	
) RPT
ORDER BY  [Rank], [Date],[Leave Accrued] asc


--Make sure the last accrual date is not greater than the report's end date
UPDATE @Statement 
SET [DATE] =@Date
WHERE [Description] like 'Leave Accrued'
AND [Date] > @Date


UPDATE @Statement
SET  [Leave Remaining] = ST4.[Leave Remaining]
FROM @Statement ST3
LEFT JOIN (
	SELECT ST1.ID, sum(isnull(ST2.[Leave Accrued],0)) as [Leave Remaining]
	FROM @Statement ST1
	LEFT JOIN (SELECT * FROM @Statement) ST2
	ON ST2.[id] <= ST1.[id]
	WHERE ST1.[Leave Accrued] is not null
	GROUP BY (ST1.ID)
	) ST4
ON ST3.ID = ST4.ID
WHERE ST4.ID is not null
	

SELECT [Description],convert(varchar,[Date],103) as [Date],round(sum([Leave Accrued]),3) as [LeaveAccrued],round(max([Leave Remaining]),3) as [LeaveRemaining], min([Approver] ) as [Approver]
FROM @Statement
WHERE NOT ([Description] like 'Leave %' AND [Leave Accrued] = 0)
GROUP BY [Date],[Description]
ORDER BY convert(varchar,[Date],111),[Description] desc


 


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO