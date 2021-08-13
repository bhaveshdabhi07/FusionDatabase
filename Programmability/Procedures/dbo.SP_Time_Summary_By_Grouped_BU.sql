SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Time_Summary_By_Grouped_BU]
(
	@CycStart datetime,
	@CycEnd datetime
)

AS
----------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-07-29
----------------------------------------------

--cv_TimeSummaryReport


DECLARE @CalDay as DateTime
--DECLARE @CycStart as DateTime
--DECLARE @CycEnd as DateTime
--SET @CycStart =   '2021/07/01 00:00:00'
--SET @CycEnd =  '2021/07/29 23:59:59'



SET ANSI_WARNINGS OFF
SET NOCOUNT ON


-- STEP 1 : Populate a temporary calendar with ALL days in the desired range.
DECLARE @Calendar Table
(
id int Identity(1,1),
CalDay datetime,
LeaveProfileID int
)
SET @CalDay = @CycStart
WHILE @CalDay <= @CycEnd
BEGIN
	INSERT INTO @Calendar (CalDay)
	SELECT  @CalDay
	SET @CalDay = DateAdd(d,1,@CalDay)
END


DECLARE @TSSummed TABLE
(
UserID Int,
StaffID Int,
TSJobDepartmentID Int,
TotalHrs float,
HolidayHrs float,
IsWeekend bit,
IsHoliday bit
)

-- STEP 2 : Get the number of hours worked and leave taken during the time period
DECLARE @Temp Table
(
StaffID int,
IsContractor bit,
Firstname varchar(255),
LastName varchar (255),
StaffNum varchar(50),
CountryID int,
DivisionID int,
DepartmentID int,
HoursPerDay decimal(18,4),
MinHours decimal(18,4),
HoursCaptured decimal(18,4),
CostPerHour decimal(18,4),
AnnualLeaveHours decimal(18,4),
SickLeaveHours decimal(18,4),
FamilyLeaveHours decimal(18,4),
StudyLeaveHours decimal(18,4),
MaternityLeaveHours decimal(18,4),
UnpaidLeaveHours decimal(18,4),
DiscretionaryLeaveHours decimal(18,4),
PollinationHours decimal(18,4),
WeekendHours decimal(18,4),
PublicHolidayHours decimal(18,4),
LeavePublicHolidayHours decimal(18,4),
TotalHours decimal(18,4),
CasualLeaveHours decimal(18,4),
OvertimeLeaveHours decimal(18,4),
BonusLeaveHours decimal(18,4)
)



INSERT INTO @Temp (StaffID,IsContractor,Firstname,LastName,StaffNum, CountryID,DivisionID,DepartmentID,HoursPerDay,MinHours,AnnualLeaveHours, SickLeaveHours,FamilyLeaveHours,StudyLeaveHours, MAternityLeaveHours,UnpaidLEaveHours,DiscretionaryLeaveHours,CasualLeaveHours,OvertimeLeaveHours,BonusLeaveHours)
SELECT 
	B.StaffID,
	B.IsContractor ,
	B.Firstname, 
	B.SurName, 
	B.StaffNum, 
	B.CountryID, 
	B.DepartmentID, 
	B.JobDepartment ,
	[HoursPerDay], 
	[HoursPerDay] * sum( B.IsWorkDay) ,
	sum(Annual), 
	sum(sick), 
	sum(Family), 
	sum(Study), 
	sum(Maternity), 
	sum(Unpaid), 
	sum(Discretionary), 
	SUM(Casual),
	sum(Overtime),
	sum(Bonus)
FROM ( 
	SELECT 
		convert(varchar,A.CalDay,111) as [Calday], 
		A.StaffID,
		A.IsContractor ,
		A.Firstname, 
		A.SurName, 
		A.StaffNum, 
		A.CountryID, 
		A.DepartmentID,  
		A.JobDepartment ,
		[HoursPerDay] , 
		A.IsWorkDay ,
		sum(Annual) as [Annual], 
		sum(sick) as [Sick], 
		sum(Family) as [Family], 
		sum(Study) as [Study], 
		sum(Maternity) as [Maternity], 
		sum(Unpaid) as [Unpaid], 
		sum(Discretionary) as [Discretionary], 
		sum(A.Casual) as [Casual],
		sum(A.Overtime) as [Overtime],
		sum(A.Bonus) as [Bonus]
	FROM (
		SELECT Calday, S.StaffID,isnull(S.IsContractor,S.isContract) as [IsContractor] ,S.DateEmployed, CASE WHEN isnull(S.isActive,1) = 0 Then S.TerminationDate ELSE '9999/01/01' END as [Terminated]  , S.Firstname, S.Surname, S.StaffNum, isnull(LPD.HoursPerDay,8) as [HoursPerDay], LPD.CountryID,S.DepartmentID, 
		isnull(SL.ChangedToDeptID , S.JobDepartment ) as [JobDepartment],
		CASE WHEN (charindex(convert(varchar,datepart(dw,C.CalDay)), LPD.WorkDays) > 0) THEN 1 ELSE 0 END as [IsWorkDay],
		CASE WHEN PH.[DATE] is not null THEN 1 ELSE 0 END as [PublicHoliday],
		--dylan 2019/03/13 changed case statement to be in line with leave SP
		CASE WHEN LeaveType like '%annual%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Annual],
		CASE WHEN LeaveType like '%sick%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Sick],
		CASE WHEN LeaveType like '%family%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Family],
		CASE WHEN LeaveType like '%study%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Study],
		CASE WHEN LeaveType like '%ternity%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Maternity],
		CASE WHEN LeaveType like '%unpaid%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Unpaid],
		CASE WHEN LeaveType like '%discretionary%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Discretionary],
		CASE WHEN LeaveType like '%casual%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Casual],
		CASE WHEN LeaveType like '%overtime%' THEN isnull(L.TotalHours,0) ELSE 0 END  as [Overtime],
		
		CASE WHEN LeaveType NOT like '%annual%' AND
				  LeaveType NOT like '%sick%' AND
				  LeaveType NOT like '%family%' AND
				  LeaveType NOT like '%study%' AND
				  LeaveType NOT like '%ternity%' AND
				  LeaveType NOT like '%unpaid%' AND
				  LeaveType NOT like '%discretionary%' AND
				  LeaveType NOT like '%casual%' AND
				  LeaveType NOT like '%overtime%'
		THEN isnull(L.TotalHours,0) ELSE 0 END  as [Bonus]

		FROM Staff S
		LEFT JOIN LeaveProfileDetails LPD 
			ON LPD.LeavedefaultID = S.LeaveProfileID
		CROSS JOIN @Calendar C
		LEFT JOIN (SELECT distinct [Date], ThisYear,CountryID, isnull(isOptional,0) as [isOptional] FROM PublicHoliday) PH
			ON PH.CountryID = LPD.CountryID  AND ((C.CalDay = PH.[Date] AND isnull(PH.thisYear,0) = 1) OR (month(C.Calday) = month(PH.[Date]) AND day(C.Calday) = day(PH.[Date]) AND isnull(PH.thisYear,0) = 0))
		LEFT JOIN  (SELECT    
						U.StaffID,  
						[TimesheetDate], 
						M.ModuleName as [LeaveType], 
						sum(HoursDone) as [TotalHours]  
					FROM (
							SELECT TimesheetID, convert(varchar,TimesheetDate,111) as [TimesheetDate] , DeveloperID as [UserID], ProjectID, ModuleID, HoursDone  FROM Timesheet 
							WHERE TimesheetID NOT IN (SELECT isnull(TimesheetID,0) FROM TimesheetBilling)
							UNION ALL
							SELECT TimesheetID, convert(varchar,TimesheetDate,111) as [TimesheetDate] , [UserID], ProjectID, ModuleID, TotalHours  FROM TimesheetBilling 
						)  TS
					LEFT JOIN Modules M 
						ON TS.ModuleID= M.ModuleID
					LEFT JOIN (SELECT  * FROM Lookup) LTRC 
						ON M.TimesheetReportCatID = LTRC.LookupID
					LEFT JOIN (SELECT UserID, StaffID FROM USERS ) U
						ON TS.UserID = U.USerID
					WHERE LTRC.Value like '%Leave%'
					GROUP BY U.StaffID, TS.Timesheetdate,M.ModuleName
					) L  
			ON S.StaffID = L.StaffID and convert(varchar,C.Calday,111) = convert(Varchar,L.TimesheetDate,111)
			AND PH.[Date] is null AND  (charindex(convert(varchar,datepart(dw,C.CalDay)), LPD.WorkDays) > 0)
			LEFT JOIN (	SELECT SLi.StaffID, SLi.ChangedToDeptID , convert(varchar,SLi.EffectiveDate,111) as [EffectiveDate], convert(varchar,isnull(min(slii.Effectivedate),'3000/12/31'),111) as [ToDate]
				FROM Staff_Log  SLi 
				LEFT JOIN (SELECT  StaffID, EffectiveDate  FROM  Staff_Log ) SLii
							ON SLi.StaffID = SLii.StaffID  AND convert(varchar,SLi.EffectiveDate,111) < convert(varchar,SLii.EffectiveDate,111) 
							GROUP BY SLi.StaffID,  convert(varchar,SLi.EffectiveDate,111),ChangedToDeptID 
							UNION ALL
							SELECT Sli.StaffID, ChangedFromDeptID, '1899/01/01', convert(varchar,EffectiveDate,111)  FROM Staff_log SLi 
							WHERE Sli.ID in (SELECT min(id) FROM Staff_Log GROUP BY StaffID)
							) SL
				ON S.StaffID = SL.StaffID AND @Cycend  BETWEEN SL.EffectiveDate and SL.todate 
		WHERE rtrim(isnull(S.Staffnum,'')) <> ''
	)A
	WHERE  Calday between A.DateEmployed AND A.Terminated 
	AND  (A.JobDepartment in ( 0 ) OR '0' = convert(varchar,'0'))
	
	GROUP BY convert(varchar,A.CalDay,111), A.StaffID, A.IsContractor , A.CountryID,A.DepartmentID, A.[JobDepartment],[HoursPerDay], A.Firstname,A.Surname, A.JobDepartment, A.StaffNum, A.IsWorkDay
) B
GROUP BY B.StaffID,B.IsContractor ,B.Firstname, B.SurName, B.StaffNum, B.CountryID, B.DepartmentID, B.JobDepartment ,[HoursPerDay]
ORDER BY B.Firstname 


--STEP 2.4 - make leave hours display for all business units regardless of which unit the leave days were taken in
UPDATE @Temp
SET 
	AnnualLeaveHours =  CASE WHEN TT.AnnualLeaveHours  = 0 THEN null ELSE TT.AnnualLeaveHours END,
	SickLeaveHours = CASE WHEN TT.SickLeaveHours = 0 THEN null ELSE TT.SickLeaveHours END,
	FamilyLeaveHours= CASE WHEN TT.FamilyLeaveHours = 0 THEN null ELSE TT.FamilyLeaveHours END,
	StudyLeaveHours = CASE WHEN  TT.StudyLeaveHours = 0 THEN null ELSE TT.StudyLeaveHours END,
	MaternityLeaveHours = CASE WHEN TT.MaternityLeaveHours = 0 THEN null ELSE TT.MaternityLeaveHours END,
	UnpaidLeaveHours = CASE WHEN  TT.UnpaidLeaveHours = 0 THEN null ELSE TT.UnpaidLeaveHours END,
	DiscretionaryLeaveHours = CASE WHEN  TT.DiscretionaryLeaveHours = 0 THEN null ELSE TT.DiscretionaryLeaveHours END,
	CasualLeaveHours = CASE WHEN  TT.CasualLeaveHours = 0 THEN null ELSE TT.CasualLeaveHours END,
	OvertimeLeaveHours = CASE WHEN  TT.OvertimeLeaveHours = 0 THEN null ELSE TT.OvertimeLeaveHours END,
	BonusLeaveHours = CASE WHEN  TT.BonusLeaveHours = 0 THEN null ELSE TT.BonusLeaveHours END
FROM @Temp T 
LEFT JOIN (SELECT StaffID, 
			sum(isnull(AnnualLeaveHours,0)) as [AnnualLeaveHours],
			sum(isnull(SickLeaveHours,0)) as [SickLeaveHours],
			sum(isnull(FamilyLeaveHours,0)) as [FamilyLeaveHours],
			sum(isnull(StudyLeaveHours,0)) as [StudyLeaveHours],
			sum(isnull(MaternityLeaveHours,0)) as [MaternityLeaveHours],
			sum(isnull(UnpaidLeaveHours,0)) as [UnpaidLeaveHours],
			sum(isnull(DiscretionaryLeaveHours,0)) as [DiscretionaryLeaveHours],
			sum(isnull(CasualLeaveHours,0)) as [CasualLeaveHours],
			sum(isnull(OvertimeLeaveHours,0)) as [OvertimeLeaveHours],
			sum(isnull(BonusLeaveHours,0)) as [BonusLeaveHours]
			
			FROM @Temp Group By StaffID ) TT
ON T.StaffID = TT.StaffID


--SETP 2.5 - Get the summed total hours captured in Timesheets.
INSERT INTO @TSSummed(UserID,StaffID, TSJobDepartmentID,TotalHrs,IsWeekend, IsHoliday,HolidayHrs)
SELECT 
	T.DeveloperID, 
	S.StaffID, 
	P.JobDepartmentID, 
	SUM(ISNULL(CASE WHEN M.ModuleName NOT LIKE '%Holiday%' THEN HoursDone ELSE 0 END,0)) AS [TSHours],
	--SUM(ISNULL(HoursDone,0)) AS [TSHours],
	CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 1 ELSE 0 END As [ISWeekend],
	CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 0 ELSE (CASE WHEN PH.PublicHolidayID is not null THEN 1 ELSE 0 END) END as [IsHoliday] ,
	SUM(ISNULL(CASE WHEN M.ModuleName LIKE '%Holiday%' THEN HoursDone ELSE 0 END,0)) AS [HolidayHrs]
FROM Timesheet T
LEFT JOIN (SELECT UserID , StaffID FROM USers) U
	ON T.DeveloperID = u.UserID 
LEFT JOIN (SELECT StaffID, CountryID FROM Staff ) S
	ON U.StaffID = S.StaffID
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
	ON P.ProjectID = T.ProjectID
LEFT JOIN Modules M
	ON M.ModuleID = T.ModuleID  
LEFT JOIN Lookup LTRC 
	ON M.TimesheetReportCatID = LTRC.LookupID
LEFT JOIN (SELECT PublicHolidayID, [Date],L.Value as [Country], ThisYear  FROM PublicHoliday PH Left JOIN Lookup L ON PH.CountryID = LookupID  where isnull(IsOptional ,0) = 0 ) PH
	ON  S.CountryID like PH.Country AND
		((convert(varchar, T.TimesheetDate ,111) =  convert(varchar, PH.[Date], 111 ) AND PH.thisYear =1 )
		OR  
		(Day(T.TimesheetDate) =  Day(PH.[Date]) AND Month(T.TimesheetDate) =  Month(PH.[Date])  AND PH.thisYear =0 ))
WHERE T.TimesheetID NOT IN (SELECT TimesheetID FROM TimesheetBilling)
		AND T.TimesheetDate BETWEEN @CycStart AND @CycEnd
		AND ISNULL(LTRC.Value,'') NOT like '%Leave%'
GROUP BY T.DeveloperID,CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 1 ELSE 0 END, P.JobDepartmentID,S.StaffID, T.TimesheetDate,
PH.PublicHolidayID

UNION ALL

SELECT 
	T.UserID, 
	S.StaffID,
	P.JobDepartmentID,
	SUM(ISNULL(CASE WHEN M.ModuleName NOT LIKE '%Holiday%' THEN T.TotalHours ELSE 0 END,0)) AS [TSHours],
	--SUM(ISNULL(T.TotalHours,0)) AS [TSHours],
	CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 1 ELSE 0 END As [ISWeekend] ,
	CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 0 ELSE (CASE WHEN PH.PublicHolidayID is not null THEN 1 ELSE 0 END) END as [IsHoliday],
	SUM(ISNULL(CASE WHEN M.ModuleName LIKE '%Holiday%' THEN T.TotalHours ELSE 0 END,0)) AS [HolidayHrs]
FROM TimesheetBilling T 
LEFT JOIN (SELECT UserID , StaffID FROM USers) U
	ON T.UserID = u.UserID 
LEFT JOIN (SELECT StaffID, CountryID, LeaveProfileID  FROM Staff ) S
	ON U.StaffID = S.StaffID
LEFT JOIN (SELECT LeaveDefaultID,CountryID  FROM LeaveProfileDetails ) LP
	ON S.LeaveProfileID = LP.LeavedefaultID 
LEFT JOIN (SELECT ProjectID, JobDepartmentID FROM Projects) P
	ON P.ProjectID = T.ProjectID
LEFT JOIN Modules M
	ON M.ModuleID = T.ModuleID
LEFT JOIN Lookup LTRC 
	ON M.TimesheetReportCatID = LTRC.LookupID
LEFT JOIN (SELECT PublicHolidayID, [Date], CountryID , ThisYear  FROM PublicHoliday PH  where isnull(IsOptional ,0) = 0 ) PH
	ON  LP.CountryID like PH.CountryID AND
		((convert(varchar, T.TimesheetDate ,111) =  convert(varchar, PH.[Date], 111 ) AND PH.thisYear =1 )
		OR  
		(Day(T.TimesheetDate) =  Day(PH.[Date]) AND Month(T.TimesheetDate) =  Month(PH.[Date])  AND PH.thisYear =0 ))
WHERE T.TimesheetDate BETWEEN @CycStart AND @CycEnd
		AND ISNULL(LTRC.Value,'') NOT like '%Leave%'
GROUP BY T.UserID,CASE WHEN datepart(dw, T.TimesheetDate) in (1,7) THEN 1 ELSE 0 END, P.JobDepartmentID ,S.StaffID, T.TimesheetDate,
PH.PublicHolidayID



-- STEP 3 : Get the total Non-Cross-Pollination hours captured in timesheets for the period
UPDATE @Temp   SET 
HoursCaptured = TS.[TotalHrs]
FROM @Temp A
LEFT JOIN (SELECT StaffID, TSJobDepartmentID  , sum(ISNULL(TotalHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE isHoliday = 0 GROUP BY StaffID,TSJobDepartmentID) TS
ON A.StaffID = TS.StaffID AND A.DepartmentID = TS.TSJobDepartmentID 

-- STEP 4 : Get the total Cross-Pollination hours captured in timesheets for the period
UPDATE @Temp SET
PollinationHours = ISNULL(B.[TotalHrs],0)
FROM @TEMP T
LEFT JOIN (	--Have to sum this here in case there was more than one additional business unit worked on
			SELECT A.StaffID, A.DepartmentID,  sum(isnull(TS.[TotalHrs],0)) as [TotalHrs]  FROM @Temp A
			LEFT JOIN (SELECT StaffID, TSJobDepartmentID, sum(ISNULL(TotalHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE isHoliday = 0 GROUP BY StaffID,TSJobDepartmentID) TS
			ON A.StaffID = TS.StaffID AND A.DepartmentID <> TS.TSJobDepartmentID 
			GROUP BY A.StaffID, A.DepartmentID
		) B
ON T.StaffID = B.StaffID AND T.DepartmentID = B.DepartmentID


UPDATE  @Temp
SET MinHours = HoursCaptured 
where IsContractor = 1


-- STEP 5 : Get the total Weekend hours captured in timesheets for the period
UPDATE @Temp
SET WeekendHours = ISNULL(TS.[TotalHrs],0),
HoursCaptured = isnull(HoursCaptured,0) - isnull(TSInBU.[TotalHrs],0),
PollinationHours =isnull(PollinationHours,0) - (ISNULL(TS.[TotalHrs],0) - isnull(TSInBU.[TotalHrs],0))
FROM @Temp A
LEFT JOIN (SELECT StaffID,  sum(ISNULL(TotalHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE isHoliday = 0 AND isWeekend = 1 GROUP BY StaffID) TS
ON A.StaffID = TS.StaffID
LEFT JOIN (SELECT StaffID, TSJobDepartmentID  , sum(ISNULL(TotalHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE isHoliday = 0 AND isWeekend = 1 GROUP BY StaffID ,TSJobDepartmentID) TSInBU
ON A.StaffID = TSInBU.StaffID AND A.DepartmentID = TSInBU.TSJobDepartmentID


-- STEP 6 : Get the total Public Holiday hours captured in timesheets for the period
UPDATE @Temp
SET LeavePublicHolidayHours = ISNULL(TS.TotalHrs,0)
FROM @Temp A
LEFT JOIN (SELECT StaffID, /*TSJobDepartmentID,*/ sum(ISNULL(HolidayHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE /*isHoliday = 1 AND*/ isWeekend = 0 GROUP BY StaffID /*,TSJobDepartmentID*/) TS
ON A.StaffID = TS.StaffID /*AND A.DepartmentID = TS.TSJobDepartmentID --because leave hours should display for all units */



-- STEP 7 : Get the total Public Holiday WORK CODE hours captured in timesheets for the period
UPDATE @Temp
SET PublicHolidayHours = ISNULL(TS.TotalHrs,0)
FROM @Temp A
LEFT JOIN (SELECT StaffID, /*TSJobDepartmentID  ,*/ sum(ISNULL(TotalHrs,0)) as [TotalHrs]  FROM @TSSummed WHERE isHoliday = 1 AND isWeekend = 0 GROUP BY StaffID /*,TSJobDepartmentID*/) TS
ON A.StaffID = TS.StaffID --AND A.DepartmentID = TS.TSJobDepartmentID     --because leave hours should display for all units


-- STEP 8 : Get total hours worked
UPDATE @Temp
SET TotalHours = (ISNULL(HoursCaptured,0) ) + ISNULL(PollinationHours,0) + ISNULL(WeekendHours,0) + ISNULL(PublicHolidayHours,0) + ISNULL(LeavePublicHolidayHours,0) + ISNULL(AnnualLeaveHours,0) + ISNULL(DiscretionaryLeaveHours,0) + ISNULL(FamilyLeaveHours,0) + ISNULL(StudyLeaveHours,0) + ISNULL(MaternityLeaveHours,0) + ISNULL(UnpaidLeaveHours,0) + ISNULL(SickLeaveHours,0) + ISNULL(CasualLeaveHours,0) /*+ ISNULL(OvertimeLeaveHours,0) seems this should not be included as its not in the final report (i imagine its name offends one of the 3 letter acronym companies...)*/ + ISNULL(BonusLeaveHours,0)



-- STEP 9 : Final Report
SELECT 
LGBU.Department as [Department],
Firstname + ' ' + LastName as [Staff Name], 
T.StaffNum AS [Staff No.],
dbo.fnFormatNumber(CASE WHEN T.MinHours = 0 THEN null ELSE T.MinHours END) as [Min Total Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.HoursCaptured,0) = 0 THEN null ELSE T.HoursCaptured  END) as [Total Project Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.PollinationHours,0) = 0 THEN null ELSE T.PollinationHours END) as [Total Non-Project Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.WeekendHours,0) = 0 THEN null ELSE T.WeekendHours END) as [Weekend Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.PublicHolidayHours,0) = 0 THEN null ELSE T.PublicHolidayHours END) as [Public Holiday Project Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.LeavePublicHolidayHours,0) = 0 THEN null ELSE T.LeavePublicHolidayHours END) as [Public holiday],
dbo.fnFormatNumber(CASE WHEN ISNULL(AnnualLeaveHours,0) = 0 THEN null ELSE AnnualLeaveHours END) as [Annual],
dbo.fnFormatNumber(CASE WHEN ISNULL(SickLeaveHours,0) = 0 THEN null ELSE SickLeaveHours END) as [Sick],
dbo.fnFormatNumber(CASE WHEN ISNULL(FamilyLeaveHours,0) = 0 THEN null ELSE FamilyLeaveHours END) as [Family],
dbo.fnFormatNumber(CASE WHEN ISNULL(DiscretionaryLeaveHours,0) = 0 THEN null ELSE DiscretionaryLeaveHours END) as [Discretionary],
dbo.fnFormatNumber(CASE WHEN ISNULL(StudyLeaveHours,0) = 0 THEN null ELSE StudyLeaveHours END) as [Study],
dbo.fnFormatNumber(CASE WHEN ISNULL(UnpaidLeaveHours,0) = 0 THEN null ELSE UnpaidLeaveHours END) as [Unpaid],
dbo.fnFormatNumber(CASE WHEN ISNULL(MaternityLeaveHours,0) = 0 THEN null ELSE MaternityLeaveHours END) as [(Ma/Pa)ternity],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.CasualLeaveHours,0) = 0 THEN null ELSE CasualLeaveHours END) as [Casual],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.BonusLeaveHours,0) = 0 THEN null ELSE BonusLeaveHours END) as [Bonus],
--dbo.fnFormatNumber(CASE WHEN ISNULL(T.TotalHours,0) > MinHours THEN ISNULL(T.TotalHours,0) - MinHours ELSE Null END) as [Overtime Hours],
dbo.fnFormatNumber(ISNULL(T.TotalHours,0) - MinHours) as [Overtime Hours],
dbo.fnFormatNumber(CASE WHEN ISNULL(T.TotalHours,0) = 0 THEN null ELSE T.TotalHours END) AS [Total Time],
--dbo.fnFormatNumber(CASE WHEN ISNULL(T.TotalHours,0) > isnull(MinHours,0) AND isnull(MinHours,0) <> 0 THEN (ISNULL(T.TotalHours,0) - MinHours) / (T.MinHours / isnull(HoursPerDay,8))  ELSE null END) as [Avg. Daily Overtime Hours]
dbo.fnFormatNumber(CASE WHEN isnull(MinHours,0) <> 0 THEN (ISNULL(T.TotalHours,0) - MinHours) / (T.MinHours / isnull(HoursPerDay,8))  ELSE null END) as [Avg. Daily Overtime Hours]
FROM @Temp T
Left Join (Select Distinct LDEP.LookupID,LGBU.Value as [Department] From Lookup LDEP Left Join Lookup LGBU on LDEP.Hierarchy = LGBU.LookupID Where LDEP.Class = 'jobdepartment') LGBU
ON T.DepartmentID = LGBU.LookupID

--LEFT JOIN Lookup LDep
--	ON T.DepartmentID = LDep.LookupID
--LEFT JOIN Lookup LGBU
--	ON LDEP.LookupID = LGBU.Hierarchy



UNION ALL 

SELECT
'<H>' AS [Department],
'' AS [Staff Name],
'' AS [Staff No.],
dbo.fnFormatNumber(SUM(T.MinHours)) AS [Min Total Hrs],
dbo.fnFormatNumber(SUM(T.HoursCaptured)) AS [Total Project Hours],
dbo.fnFormatNumber(SUM(ISNULL(T.PollinationHours,0))) as [Total Non-Project Hours],
dbo.fnFormatNumber(SUM(ISNULL(T.WeekendHours,0))) as [Weekend Hrs],
dbo.fnFormatNumber(SUM(ISNULL(T.PublicHolidayHours,0))) as [Public Holiday Project Hours],
dbo.fnFormatNumber(SUM(ISNULL(T.LeavePublicHolidayHours,0))) as [Public holiday],
dbo.fnFormatNumber(SUM(ISNULL(AnnualLeaveHours,0))) as [Annual],
dbo.fnFormatNumber(SUM(ISNULL(SickLeaveHours,0))) as [Sick],
dbo.fnFormatNumber(SUM(ISNULL(FamilyLeaveHours,0))) as [Family],
dbo.fnFormatNumber(SUM(ISNULL(DiscretionaryLeaveHours,0))) as [Discretionary],
dbo.fnFormatNumber(SUM(ISNULL(StudyLeaveHours,0))) as [Study],
dbo.fnFormatNumber(SUM(ISNULL(UnpaidLeaveHours,0))) as [Unpaid],
dbo.fnFormatNumber(SUM(ISNULL(MaternityLeaveHours,0))) as [(Ma/Pa)ternity],
dbo.fnFormatNumber(SUM(ISNULL(CasualLeaveHours,0))) as [Casual],
dbo.fnFormatNumber(SUM(ISNULL(BonusLeaveHours,0))) as [Bonus],
dbo.fnFormatNumber(SUM(ISNULL(T.TotalHours,0) - ISNULL(MinHours,0))) as [Overtime Hrs],
dbo.fnFormatNumber(SUM(ISNULL(T.TotalHours,0))) AS [Total Time],
'' AS [Avg. Daily Overtime Hrs] 
FROM @Temp T


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO