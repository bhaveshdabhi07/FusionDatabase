SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_Leave_Statement] (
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
Created by : Hal Fynn
Created date : 2015/01/01 00:00
Last modified by: Freddy Schlechter
Last modified : 2020/07/13 14:19

DO NOT MAKE A SINGLE CHANGE TO THIS VIEW!!! EVER!!!!
***************************************************************************/
SET ANSI_WARNINGS OFF
SET NOCOUNT ON

DECLARE @Date as datetime
DECLARE @Where as VARCHAR(8000)
SET @Date = @ToDate
SET @Date = DateAdd(day,1,@ToDate)
Set @Date = DateAdd(second,-1,@ToDate)
SET @Where = ' AND S.StaffID = ' + Convert(varchar,@StaffID)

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
	StatLeaveCycleMonths int, 
	StatLeaveAccrueMonths int,
	StatLeaveAccrueTerms int,
	NonStatLeaveCycleMonths int, 
	NonStatLeaveAccrueMonths int,
	NonStatLeaveAccrueTerms int,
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
	StatCycleNo int,
	StatCycleStart datetime,
	StatCycleEnd datetime,
	NonStatCycleNo int,
	NonStatCycleStart datetime,
	NonStatCycleEnd datetime,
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
	StatLeavePerYear float,
	NonStatLeavePerYear float,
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
	StatLeaveAccrued float,
	NonStatLeaveAccrued float,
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
	StatLeaveDayTaken float,
	NonStatLeaveDayTaken float,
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
	StatLeaveDayPending float,
	NonStatLeaveDayPending float,
	--Roll-Overs
	AnnualCarryOverLeave float,
	StatCarryOverLeave float,
	NonStatCarryOverLeave float,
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
	BonusLeaveDayReset float,
	StatLeaveDayReset float,
	NonStatLeaveDayReset float
)
INSERT INTO #Staff
EXEC SP_LeaveVIEWCalc @Date,@Where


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
[Approver] varchar(1000),
[Rank2] int
)

INSERT INTO @Statement ([Description],[Date],[Leave Accrued],[Leave Remaining],[Approver],[Rank2])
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

	WHEN @LeaveType like 'statutory' THEN Round([Statutory Leave Accrued],8)
	WHEN @LeaveType like 'non-statutory' THEN Round([Non-Statutory Leave Accrued],8)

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

	WHEN @LeaveType like 'statutory' THEN Round([Statutory Leave Remaining],8)
	WHEN @LeaveType like 'non-statutory' THEN Round([Non-Statutory Leave Remaining],8)

	WHEN @LeaveType IN (SELECT LeaveType FROM LeaveType WHERE isnull(isStd,0) = 0) THEN Round([Bonus Leave Remaining],8) 
END as [Leave Remaining],
[Approver],
[Rank2]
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
	--Round(Sum(isnull(StatLeaveAccrued,0)) - Sum(isnull(S.StatLeaveDayTaken,0)),8)  as [Statutory Leave Accrued],
	--Round(Sum(isnull(StatLeaveAccrued,0)) - Sum(isnull(S.StatLeaveDayTaken,0)),8)  as [Statutory Leave Remaining],
	--Round(Sum(isnull(NonStatLeaveAccrued,0)) - Sum(isnull(S.NonStatLeaveDayTaken,0)),8)  as [Non-Statutory Leave Accrued],
	--Round(Sum(isnull(NonStatLeaveAccrued,0)) - Sum(isnull(S.NonStatLeaveDayTaken,0)),8)  as [Non-Statutory Leave Remaining],

	Round(Sum(isnull(StatLeaveAccrued,0))+ Sum(isnull(StatCarryOverLeave,0)) - Sum(isnull(S.StatLeaveDayTaken,0)) + Sum(isnull(StatLeaveDayReset,0)),8)  as [Statutory Leave Accrued],
	Round(Sum(isnull(StatLeaveAccrued,0))+ Sum(isnull(StatCarryOverLeave,0)) - Sum(isnull(S.StatLeaveDayTaken,0)) + Sum(isnull(StatLeaveDayReset,0)),8)  as [Statutory Leave Remaining],
	Round(Sum(isnull(NonStatLeaveAccrued,0))+ Sum(isnull(NonStatCarryOverLeave,0)) - Sum(isnull(S.NonStatLeaveDayTaken,0)) + Sum(isnull(NonStatLeaveDayReset,0)),8)  as [Non-Statutory Leave Accrued],
	Round(Sum(isnull(NonStatLeaveAccrued,0))+ Sum(isnull(NonStatCarryOverLeave,0)) - Sum(isnull(S.NonStatLeaveDayTaken,0)) + Sum(isnull(NonStatLeaveDayReset,0)),8)  as [Non-Statutory Leave Remaining],

	Round(Sum(isnull(BonusLeaveAccrued,0)) - Sum(isnull(S.BonusLeaveDayTaken,0)),8)  as [Bonus Leave Accrued],
	Round(Sum(isnull(BonusLeaveAccrued,0)) - Sum(isnull(S.BonusLeaveDayTaken,0)),8)  as [Bonus Leave Remaining],
	'' AS [Approver], 
	1 as [Rank],
	1 as [Rank2]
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
	[Statutory Leave Accrued] as [Statutory Leave Accrued],
	0 as [Statutory Leave Remaining],
	[Non-Statutory Leave Accrued] as [Non-Statutory Leave Accrued],
	0  as [Non-Statutory Leave Remaining],
	S.[Bonus Leave Accrued],
	0 as [Bonus Leave Remaining],
	'' as [Approver],
	2 as [Rank],
	3 as [Rank2]
	FROM 
	(
		SELECT 
		--Only for Annual, Sick, Casual, and Family leave types
		S.StaffID,'Leave Accrued' as [Description],
		year(S.Calday) as [CalYear] , month(S.Calday) as [CalMonth], max(Day(S.calday)) as [CalD],
		Sum(isnull(S.AnnualLeaveAccrued,0)  + CASE WHEN isnull(S.AnnualLeaveDayReset ,0) <> 0 THEN - isnull(S.AnnualLeavedayTaken,0) + isnull(S.AnnualLeaveDayReset ,0) ELSE 0 END)   as [Annual Leave Accrued],
		CASE WHEN dateadd(month, isnull(S.SickLeaveAccrueMonths,0 ), S.DateEmployed) > max(Calday) THEN Sum(isnull(S.SickLeaveAccrued,0)) ELSE 0 END  as [Sick Leave Accrued],
		Sum(isnull(S.CasualLeaveAccrued,0))  as [Casual Leave Accrued],
		Sum(isnull(S.StudyLeaveAccrued,0))  as [Study Leave Accrued],
		Sum(isnull(S.FamilyLeaveAccrued,0))  as [Family Leave Accrued],
		0  as [Overtime Leave Accrued],
		0  as [Injury Leave Accrued],
		0  as [Bonus Leave Accrued],
		0 as [Statutory Leave Accrued],
		0 as [Non-Statutory Leave Accrued]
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
		CASE WHEN dateadd(month, isnull(S.SickLeaveAccrueMonths,0 ), S.DateEmployed) <= MAX(S.Calday) THEN Sum(isnull(S.SickLeaveAccrued,0))	ELSE 0 END  as [Sick Leave Accrued],
		0 as [Casual Leave Accrued],
		0 as [Study Leave Accrued],
		0 as [Family Leave Accrued],
		Sum(isnull(S.OvertimeLeaveAccrued,0)) as [Overtime Leave Accrued],
		Sum(isnull(S.InjuryLeaveAccrued,0)) as [Injury Leave Accrued],
		Sum(isnull(S.BonusLeaveAccrued,0)) as [Bonus Leave Accrued],
		Sum(isnull(S.StatLeaveAccrued,0)) as [Statutory Leave Accrued],
		Sum(isnull(S.NonStatLeaveAccrued,0)) as [Non-Statutory Leave Accrued]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay > @CycleStartDate
		GROUP BY S.StaffID,year(S.Calday),month(S.Calday),S.SickLeaveAccrueMonths, S.DateEmployed
		HAVING Sum(isnull(S.CasualLeaveAccrued,0)) + Sum(isnull(S.SickLeaveAccrued,0)) +	Sum(isnull(S.StudyLeaveAccrued,0))+	Sum(isnull(S.FamilyLeaveAccrued,0))  +	Sum(isnull(S.OvertimeLeaveAccrued,0))  +	Sum(isnull(S.InjuryLeaveAccrued,0))  +	Sum(isnull(S.BonusLeaveAccrued,0)) + Sum(isnull(S.StatLeaveAccrued,0)) + Sum(isnull(S.NonStatLeaveAccrued,0)) > 0
		
		
	) S
	Group by S.CalYear, S.CalMonth, S.CalD, S.[Annual Leave Accrued], S.[Sick Leave Accrued],S.[Casual Leave Accrued],S.[Family Leave Accrued],S.[Study Leave Accrued],S.[Overtime Leave Accrued],S.[Injury Leave Accrued], S.[Description],S.[Bonus Leave Accrued],S.[Statutory Leave Accrued],S.[Non-Statutory Leave Accrued]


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
	- S.[Statutory Leave Taken],
	0 as [Statutory Leave Remaining],
	- S.[Non-Statutory Leave Taken] ,
	0  as [Non-Statutory Leave Remaining],
	- S.[Bonus Leave Taken],
	0 as [Bonus Leave Remaining],
	SAP1.Approver,
	2 as [Rank],
	[Rank2]
	FROM 
	(
		SELECT 
		S.StaffID,
		S.CalDay,
		'Leave Day Taken' as [Description],
		Sum(CASE WHEN isnull(S.AnnualLeaveDayTaken,0) < 0 THEN 0 ELSE isnull(S.AnnualLeaveDayTaken,0) END)  as [Annual Leave Taken],
		Sum(isnull(S.SickLeaveDayTaken,0))  as [Sick Leave Taken],
		Sum(isnull(S.CasualLeaveDayTaken,0))  as [Casual Leave Taken],
		Sum(CASE WHEN isnull(S.StudyLeaveDayTaken,0) < 0 THEN 0 ELSE isnull(S.StudyLeaveDayTaken,0) END) as [Study Leave Taken],
		Sum(isnull(S.FamilyLeaveDayTaken,0))  as [Family Leave Taken],
		Sum(isnull(S.DiscretionaryLeaveDayTaken,0))  as [Discretionary Leave Taken],
		Sum(isnull(S.MaternityLeaveDayTaken,0))  as [Maternity Leave Taken],
		Sum(isnull(S.UnpaidLeaveDayTaken,0))  as [Unpaid Leave Taken],
		Sum(isnull(S.OvertimeLeaveDayTaken,0))  as [Overtime Leave Taken],
		Sum(isnull(S.InjuryLeaveDayTaken,0))  as [Injury Leave Taken],

        Sum(CASE WHEN isnull(S.StatLeaveDayTaken,0) < 0 THEN 0 ELSE isnull(S.StatLeaveDayTaken,0) END) as [Statutory Leave Taken],
        Sum(CASE WHEN isnull(S.NonStatLeaveDayTaken,0) < 0 THEN 0 ELSE isnull(S.NonStatLeaveDayTaken,0) END) as [Non-Statutory Leave Taken],

		Sum(isnull(S.BonusLeaveDayTaken,0))  as [Bonus Leave Taken],
		Max(LeaveApprover1) as [LeaveApprover1],
		Max(LeaveApprover2) as [LeaveApprover2],
		Max(LeaveApprover3) as [LeaveApprover3],
		3 as [Rank2]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND (isnull(S.AnnualLeaveDayTaken,0) + isnull(S.SickLeaveDayTaken,0)  + isnull(S.CasualLeaveDayTaken,0) + isnull(S.StudyLeaveDayTaken,0)+ isnull(S.FamilyLeaveDayTaken,0) + isnull(S.DiscretionaryLeaveDayTaken,0)+ isnull(S.MaternityLeaveDayTaken,0) + isnull(S.UnpaidLeaveDayTaken,0) + isnull(S.OvertimeLeaveDayTaken,0) + isnull(S.BonusLeaveDayTaken,0) + isnull(S.StatLeaveDayTaken,0) + isnull(S.NonStatLeaveDayTaken,0) <> 0  )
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
		Sum(isnull(S.StatLeaveDayPending,0))  as [Statutory Leave Taken],
		Sum(isnull(S.NonStatLeaveDayPending,0))  as [Non-Statutory Leave Taken],
		Sum(isnull(S.BonusLeaveDayPending,0))  as [Bonus Leave Taken],
		null,null,null,
		2 as [Rank2]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND (isnull(S.AnnualLeaveDayPending,0) + isnull(S.SickLeaveDayPending,0)+ isnull(S.CasualLeaveDayPending,0) + isnull(S.StudyLeaveDayPending,0)+ isnull(S.FamilyLeaveDayPending,0) + isnull(S.DiscretionaryLeaveDayPending,0)+ isnull(S.MaternityLeaveDayPending,0) + isnull(S.UnpaidLeaveDayPending,0) + isnull(S.OvertimeLeaveDayPending,0) + isnull(S.BonusLeaveDayPending,0) + isnull(S.StatLeaveDayPending,0) + isnull(S.NonStatLeaveDayPending,0) <> 0  )
		GROUP BY S.StaffID,S.CalDay

		UNION ALL
		
		SELECT 
		S.StaffID,
		S.CalDay,
		'Leave Expired' as [Description],
		Sum(-isnull(S.AnnualCarryOverLeave,0))  as [Annual Leave Taken],
		0 as [Sick Leave Taken],
		0 as [Casual Leave Taken],
		0 as [Study Leave Taken],
		0 as [Family Leave Taken],
		0 as [Discretionary Leave Taken],
		0 as [Maternity Leave Taken],
		0 as [Unpaid Leave Taken],
		0 as [Overtime Leave Taken],
		0 as [Injury Leave Taken],
		Sum(-isnull(S.StatCarryOverLeave,0)) as [Statutory Leave Taken],
		Sum(-isnull(S.NonStatCarryOverLeave,0)) as [Non-Statutory Leave Taken],
		0 as [Bonus Leave Taken],
		null,null,null,
		2 as [Rank2]
		FROM #Staff S
		WHERE S.StaffID IN (@StaffID)
		AND S.CalDay Between @CycleStartDate AND @Date
		AND (isnull(S.AnnualCarryOverLeave,0)< 0 OR isnull(S.StatCarryOverLeave,0)< 0 OR isnull(S.NonStatCarryOverLeave,0)< 0)
		GROUP BY S.StaffID,S.CalDay
		
	) S
	LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(SurName,'') as [Approver], StaffID FROM Staff) SAP1
		ON S.LeaveApprover1  = SAP1.StaffID
	Group by S.CalDay, S.[Annual Leave Taken], SAP1.Approver, S.[Sick Leave Taken],S.[Casual Leave Taken], S.[Family Leave Taken], S.[Study Leave Taken], S.[Discretionary Leave Taken], S.[Maternity Leave Taken], S.[Unpaid Leave Taken], S.[Overtime Leave Taken],S.[Injury Leave Taken],S.[Bonus Leave Taken], S.[Description],S.[Statutory Leave Taken],S.[Non-Statutory Leave Taken],[Rank2]
	
	UNION ALL
	
	SELECT isnull(Firstname,'') + ' ' + isnull(SurName,'') , null as [Date], null, null,null, null, null,null, null, null, null, null, null, null, null, null, null, null, null, null,null, null, null ,null,null,null,null,null,null,0,0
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
SET [Description] =  'Leave Accrued'
WHERE [Description] like 'Leave Day Taken'
AND [Leave Accrued] > 0 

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
	

SELECT
[Description],
convert(varchar,[Date],103) as [Date],
round(sum([Leave Accrued]),3) as [Leave Accrued],
round(max([Leave Remaining]),3) as [Leave Remaining],
min([Approver] ) as [Approver]
FROM @Statement
WHERE NOT ([Description] like 'Leave %' AND [Leave Accrued] = 0)
GROUP BY [Date],[Description],[Rank2]
ORDER BY convert(varchar,[Date],111),[Rank2]


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO