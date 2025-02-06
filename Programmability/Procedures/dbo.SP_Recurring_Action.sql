SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Recurring_Action] (@RecurringActionID int, @PreviewOnly bit, @ArrayOfLinesToDelete varchar(8000))
AS

--Created by		:	Hal Fynn
--Created date		:	2017/12/05 15:45
--Last modified by	:	Bhavesh Dabhi	
--Last modified		:	2025/02/06 16:40
--Comments			:	Added Type ID to save appointment type

DECLARE @StartDate as datetime
DECLARE @EndDate as datetime
DECLARE @StartTime as datetime
DECLARE @EndTime as datetime
DECLARE @Duration as int
DECLARE @IntervalType as varchar(100)
DECLARE @IntervalIncrement as float
DECLARE @i as int 
DECLARE @Ocurrence as integer
DECLARE @IncrementDate as datetime
DECLARE @IncrementDay as varchar(50)
DECLARE @Increment as int
DECLARE @IncrementDayName as varchar(50)
DECLARE @IncrementMonth as varchar(50)
DECLARE @ExcludePublicHolidays bit
DECLARE @ActionType as varchar(50)
DECLARE @ZoneID as bigint
DECLARE @EntityContactID as bigint
DECLARE @Year as int 
DECLARE @TempDate as date

DECLARE @CalDay AS TABLE
(
ID int identity(1,1) not null,
CalDay datetime,
CalDayEnd datetime,
Unavailable bit,
UnavailableReason varchar(255),
WeekNo INT
)

DECLARE @UnavailableDay as Table
(
ID int identity (1,1) not null,
CalDay datetime,
Unavailable bit,
UnavailableReason varchar(255),
DayOfWeekNo int
)



(SELECT top 1 @StartTime = convert(varchar,ActionStartTime,108),
@EndTime = convert(varchar,ActionEndTime,108),
@Duration = DATEDIFF(minute,Cast(ActionStartTime as time), Cast(ActionEndTime as Time)),
@Ocurrence = Ocurrence,
@IncrementDate = IncrementDate,
@IncrementDay = IncrementDay,
@Increment = Increment,
@IncrementDayName = IncrementDayName,
@IncrementMonth = IncrementMonth,
@ExcludePublicHolidays = ExcludePublicHoliday,
@IntervalType = ISNULL(ActionInterval,'Daily'),
@StartDate = convert(varchar,StartDate,111) + ' ' +  convert(varchar,isnull(ActionStartTime,'1900/01/01 00:00:00'),108),
@EndDate = convert(varchar,ISNULL(EndDate,''),111),
@ActionType = ActionType,
@EntityContactID = RA.EntityContactID ,
@ZoneID =(SELECT Top 1 ZoneID FROM EntityAddress WHERE (AddressType like '%Phys%' OR Addresstype like '%Deliver%') AND EntityID = RA.EntityID ORDER BY isnull(IsDefault,0) Desc )
FROM RecurringActions RA
WHERE RecurringActionID = @RecurringActionID )

/*************************************************************************************************************************************
STEP 1 : Determine the repetition interval and count for this action
*************************************************************************************************************************************/
SET @IntervalIncrement = (SELECT CASE @IntervalType WHEN 'Monthly' THEN 1 WHEN '3 Months' THEN 3 WHEN '4 Months' THEN 4 WHEN '6 Months' THEN 6 WHEN '12 Months' THEN 12 WHEN 'Yearly' THEN 12 ELSE 0 END  )

IF isnull(@Ocurrence,0) <> 0 OR isnull(@EndDate,'') = ''
BEGIN
	 SET @EndDate = (SELECT CASE @IntervalType 
					WHEN 'Daily' THEN DATEADD(Day, isnull(@Ocurrence,1), @StartDate)
					WHEN 'Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) , @StartDate)
					WHEN 'Bi-Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 2 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Three Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 3 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Four Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 4 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Five Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 5 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Six Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 6 * ISNULL(@Increment,1) , @StartDate)
					
					WHEN 'Seven Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 7 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Eight Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 8 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Nine Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 9 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Ten Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 10 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Eleven Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 11 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Twelve Weekly' THEN DATEADD(week, isnull(@Ocurrence,1) * 12 * ISNULL(@Increment,1) , @StartDate)
					
					WHEN 'Monthly' THEN DATEADD(Month, (isnull(@Ocurrence,1) * ISNULL(@Increment,1)) , @StartDate)
					WHEN '3 Months' THEN DATEADD(Month, isnull(@Ocurrence,1) * 3 * ISNULL(@Increment,1) , @StartDate)
					WHEN '4 Months' THEN DATEADD(Month, isnull(@Ocurrence,1) * 4 * ISNULL(@Increment,1) , @StartDate)
					WHEN '6 Months' THEN DATEADD(Month, isnull(@Ocurrence,1) * 6 * ISNULL(@Increment,1) , @StartDate)
					WHEN '12 Months' THEN DATEADD(Month, isnull(@Ocurrence,1) * 12 * ISNULL(@Increment,1) , @StartDate)
					WHEN 'Annually' THEN DATEADD(Month, isnull(@Ocurrence,1) * 12 * ISNULL(@Increment,1) , @StartDate)
					END)	
END

/*************************************************************************************************************************************
STEP 2 : Populate a temporary table of days that are already unavialable
(based on public holidays, total jobs allowed per day, geo-location zones, client availability, etc...)
*************************************************************************************************************************************/

--Public Holiday exclusions
IF(@ExcludePublicHolidays = 1)
BEGIN
	SET @Year = year(@StartDate)
	WHILE @Year <= year(dateadd(year,2,@Enddate))
	BEGIN
		INSERT INTO  @UnavailableDay (Calday,Unavailable,UnavailableReason )
		SELECT Case WHEN isnull(PH.ThisYear,0) = 1 THEN PH.[Date] ELSE convert(varchar,@Year) + '/' + convert(varchar,month([Date])) + '/'  + convert(varchar,Day([Date])) END,
		1, 
		'Public holiday' + isnull(' - ' + PH.[Description],'')
		FROM PublicHoliday PH
		WHERE 
		(cast(PH.[Date] as date) BETWEEN @StartDate AND  dateadd(year,2,@Enddate) AND isnull(PH.thisYear,0) = 1 AND isnull(PH.IsWorkDay,0) = 0)
		OR
		(convert(varchar,@Year) + '/' + convert(varchar,month([Date])) + '/'  + convert(varchar,Day([Date]))  BETWEEN @StartDate AND  dateadd(year,2,@Enddate) AND isnull(PH.thisYear,0) = 0 AND isnull(PH.IsWorkDay,0) = 0)

		SET @Year = @Year + 1
	END
END


IF (@ActionType = 'Job') 
BEGIN
	--Maximum jobs per day exclusions
	INSERT INTO  @UnavailableDay (Calday,Unavailable,UnavailableReason )
	SELECT cast(isnull(CustomerDueDate,StartDate ) as date) as [JobDate],1, 'Fully booked - ' + convert(varchar,isnull(Count(JB.ProjectID),0)) + ' jobs'
	FROM Projects JB
	CROSS JOIN (SELECT top 1 isnull(SettingValue,0)  as [MaxJobs] FROM SystemSetting where SettingName like 'JOB_MAX_COUNT') SS
	LEFT JOIN (SELECT  * FROM MaxJobPerDay  ) MJPD
	ON cast(isnull(CustomerDueDate,StartDate ) as date) BETWEEN convert(varchar,MJPD.DateFrom,111) + ' 00:00:00' AND convert(varchar,MJPD.DateTo,111) + ' 23:59:59'
	WHERE JB.isJob = 1 
	AND   isnull(MJPD.MaxJob ,isnull(SS.MaxJobs,0))  > 0 
	AND cast(isnull(CustomerDueDate,StartDate )  as date) BETWEEN @StartDate AND dateAdd(year,2,@EndDate)
	GROUP BY  cast(isnull(CustomerDueDate,StartDate )  as date), isnull(MJPD.MaxJob ,SS.MaxJobs) 
	HAVING  Count(JB.ProjectID) > isnull(MJPD.MaxJob ,SS.MaxJobs) 
	
	--Blocked date-range exclusions
	DECLARE @ExcludeFrom as date
	DECLARE @ExcludeTo as date
	SET @i = 0
	SET @i = (SELECT min(ID) FROM MaxJobPerDay Where isnull(MaxJob,0) <= 0 AND ID > @i  AND (DateFrom BETWEEN  @StartDate  AND dateAdd(year,2,@EndDate) OR DateTo BETWEEN  @StartDate  AND dateAdd(year,2,@EndDate) OR (DateFrom <= @StartDate AND DateTo >=  dateAdd(year,2,@EndDate) )  ))
	WHILE @i is not null AND @i > 0 
	BEGIN 
		SET @ExcludeFrom = (SELECT Top 1 DateFrom FROM MaxJobPerDay WHERE ID = @i )
		SET @ExcludeTo = (SELECT Top 1 DateTo FROM MaxJobPerDay WHERE ID = @i )
		WHILE @ExcludeFrom <= @ExcludeTo
		BEGIN
			INSERT INTO  @UnavailableDay (Calday,Unavailable,UnavailableReason )
			SELECT @ExcludeFrom ,1, 'No bookings allowed'
			SET @ExcludeFrom = DateAdd(day,1,@ExcludeFrom)
		END
		--Move to the next exclusion range
		SET @i = (SELECT min(ID) FROM MaxJobPerDay Where isnull(MaxJob,0) <= 0 AND ID > @i  AND (DateFrom BETWEEN  @StartDate  AND dateAdd(year,2,@EndDate) OR DateTo BETWEEN  @StartDate  AND dateAdd(year,2,@EndDate) OR (DateFrom <= @StartDate AND DateTo >=  dateAdd(year,2,@EndDate) )  ))
	END
END


--Address Zone Exclusions and Client Availability Exclusions based on day of week
IF (isnull(@ZoneID,0 ) <> 0 OR isnull(@IntervalType,'Daily') in ('Daily', 'Weekly','Bi-Weekly', 'Three Weekly','Four Weekly','Five Weekly','Six Weekly') ) AND  (@ActionType in ('Job','Appointment')) 
BEGIN
	SET @TempDate = @StartDate 
	WHILE @TempDate <= dateadd(year,2,@Enddate)
	BEGIN
		INSERT INTO  @UnavailableDay (Calday,DayOfWeekNo,Unavailable )
		SELECT @TempDate,DATEPART(dw,@TempDate) ,0
		SET @TempDate = Dateadd(day,1,@TempDate)
	END


	--Zones
	UPDATE @UnavailableDay
	SET Unavailable = 1,
	UnavailableReason = isnull(EAZ.ZoneName,'') + ' zone unavailable on ' + 
						CASE DATEPART(dw,CalDay) 
							WHEN  1 THEN 'Sundays'
							WHEN  2 THEN 'Mondays'
							WHEN  3 THEN 'Tuesdays'
							WHEN  4 THEN 'Wednesdays'
							WHEN  5 THEN 'Thursdays'
							WHEN  6 THEN 'Fridays'
							WHEN  7 THEN 'Saturdays' 
						END
	FROM @UnavailableDay UD
	CROSS JOIN (SELECT Top 1 * FROM EntityAddressZone WHERE EntityAddressZoneID =@ZoneID) EAZ
	WHERE 
	@ZoneID is not null
	AND EAZ.EntityAddressZoneID is not null
	AND isnull(DayOfWeekNo,0) <> 0 
	AND
	(
		(UD.DayOfWeekNo = 1 AND isnull(EAZ.Sunday,0) = 0)
		OR
		(UD.DayOfWeekNo = 2 AND isnull(EAZ.Monday,0) = 0)
		OR
		(UD.DayOfWeekNo = 3 AND isnull(EAZ.Tuesday,0) = 0)
		OR
		(UD.DayOfWeekNo = 4 AND isnull(EAZ.Wednesday,0) = 0)
		OR
		(UD.DayOfWeekNo = 5 AND isnull(EAZ.Thursday,0) = 0)
		OR
		(UD.DayOfWeekNo = 6 AND isnull(EAZ.Friday,0) = 0)
		OR
		(UD.DayOfWeekNo = 7 AND isnull(EAZ.Saturday,0) = 0)
	)	

	--Clients
	UPDATE @UnavailableDay SET
	Unavailable = 1,
	UnavailableReason = 'Client unavailable on ' + 
						CASE DATEPART(dw,CalDay) 
							WHEN  1 THEN 'Sundays'
							WHEN  2 THEN 'Mondays'
							WHEN  3 THEN 'Tuesdays'
							WHEN  4 THEN 'Wednesdays'
							WHEN  5 THEN 'Thursdays'
							WHEN  6 THEN 'Fridays'
							WHEN  7 THEN 'Saturdays' 
						END
	FROM @UnavailableDay UD
	CROSS JOIN (SELECT Top 1 * FROM EntityContactDays WHERE EntityContactID =@EntityContactID) EAD
	WHERE
	EAD.EntityContactDaysID is not null 
	AND isnull(DayOfWeekNo,0) <> 0 
	AND
	(
		(UD.DayOfWeekNo = 1 AND isnull(EAD.Sunday,0) = 0)
		OR
		(UD.DayOfWeekNo = 2 AND isnull(EAD.Monday,0) = 0)
		OR
		(UD.DayOfWeekNo = 3 AND isnull(EAD.Tuesday,0) = 0)
		OR
		(UD.DayOfWeekNo = 4 AND isnull(EAD.Wednesday,0) = 0)
		OR
		(UD.DayOfWeekNo = 5 AND isnull(EAD.Thursday,0) = 0)
		OR
		(UD.DayOfWeekNo = 6 AND isnull(EAD.Friday,0) = 0)
		OR
		(UD.DayOfWeekNo = 7 AND isnull(EAD.Saturday,0) = 0)
	)	
	
	DELETE FROM @UnavailableDay  where Unavailable = 0
END

/*************************************************************************************************************************************
STEP 3 : Populate a temp table with a list of dates that this action should occur on (based on interval and repitions). 
*************************************************************************************************************************************/
SET @TempDate =  @EndDate 

--OPTION A: Interval based on selected weekdays of each week
IF isnull(@IntervalType,'Daily') in ('Daily') OR isnull(@IntervalType,'Daily') LIKE '%Weekly'
BEGIN

	WHILE CAST(@StartDate as Date) < CAST(@EndDate as Date) 
	BEGIN
		INSERT INTO @CalDay(CalDay, CalDayEnd,Unavailable, UnavailableReason )
		SELECT @StartDate , Dateadd(minute, isnull(@Duration, 0),@StartDate ), 0, ''

		SET @StartDate =DATEADD(DAY,1, @StartDate)
	END
	
	--Clear out the days that are not marked as visitable days
	DELETE FROM @CalDay 
	WHERE [ID] IN
	(
		SELECT C.[ID] FROM @CalDay C
		LEFT JOIN (SELECT Top 1 *  FROM RecurringActionDays WHERE RecurringActionID = @RecurringActionID) RA
			ON RA.RecurringActionID = @RecurringActionID
		WHERE 
		(DATEPART(dw,Calday) = 1 AND isnull(Sunday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 2 AND isnull(Monday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 3 AND isnull(Tuesday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 4 AND isnull(Wednesday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 5 AND isnull(Thursday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 6 AND isnull(Friday,0) = 0)
		OR 
		(DATEPART(dw,Calday) = 7 AND isnull(Saturday,0) = 0)
	)
	
	--week numbers from the start date
	UPDATE @Calday SET WeekNo = floor((ID - 1)/7) 
	
	--If this is a weekly recurrence, find the earliest available day from each week and delete the rest.
	IF @IntervalType in ( 'Weekly')
	BEGIN
		DELETE FROM @Calday WHERE ID NOT IN
		(
			SELECT min(ID)
			FROM @Calday 
			WHERE isnull(Unavailable,0) = 0
			GROUP BY WeekNo
		)
	END
	
	
	
	--If this is a 3,4,5,6...-weekly recurrence, find the earliest available day from each week and delete the rest.
	IF @IntervalType <> 'Weekly' AND @IntervalType LIKE '%Weekly'
	BEGIN
		DELETE FROM @Calday WHERE ID NOT IN
		(
			SELECT min(ID)
			FROM @Calday 
			WHERE isnull(Unavailable,0) = 0
			GROUP BY
			FLOOR(WeekNo / 
			CASE @IntervalType 
			WHEN 'Bi-Weekly' THEN 2
			WHEN 'Three Weekly' THEN 3
			WHEN 'Four Weekly' THEN 4
			WHEN 'Five Weekly' THEN 5
			WHEN 'Six Weekly' THEN 6
			
			WHEN 'Seven Weekly' THEN 7
			WHEN 'Eight Weekly' THEN 8
			WHEN 'Nine Weekly' THEN 9
			WHEN 'Ten Weekly' THEN 10
			WHEN 'Eleven Weekly' THEN 11
			WHEN 'Twelve Weekly' THEN 12 END)
		)
	END
	
END

--OPTION B: Interval based on days 1 to 31 of each month
IF isnull(@IncrementDate,'') <> '' AND  isnull(@IncrementDay,'') = ''
BEGIN
	SET @StartDate = (SELECT DATEADD(Month, CASE WHEN Day(@StartDate) > day(@IncrementDate) THEN 1 ELSE 0 END, @StartDate ))
	WHILE CAST(@StartDate as Date) < CAST(@EndDate as Date) 
	BEGIN
		SET @StartDate = (SELECT DATEADD(day, -day(@StartDate) + isnull(day(@IncrementDate ) ,1), @StartDate ))
		--The line above ensures that the day rolls over if there are fewer days in the month than the specified action day
		INSERT INTO @CalDay(CalDay, CalDayEnd,Unavailable, UnavailableReason )
		SELECT @StartDate , Dateadd(minute, isnull(@Duration, 0),@StartDate ), 0, ''

		SET @StartDate =DATEADD(Month,isnull(@Increment,0), @StartDate)
	END
END

--OPTION C: Interval based on the 1st, 2nd, 3rd, 4th, or 5th instance of a weekday of each month
IF isnull(@IncrementDay,'') <> ''
BEGIN
	WHILE CAST(@StartDate as Date) <= CAST(@EndDate as Date) 
	BEGIN
		INSERT INTO @CalDay(CalDay, CalDayEnd,Unavailable, UnavailableReason )
		SELECT @StartDate , Dateadd(minute, isnull(@Duration, 0),@StartDate ), 0, ''

		SET @StartDate =DATEADD(day,1, @StartDate)
	END
	DELETE FROM @CalDay WHERE ID NOT IN
	(
		SELECT ID FROM @CalDay WHERE DATENAME(dw, CalDay) = @IncrementDayName AND ceiling(DAY(CalDay) / 7.) = CASE @IncrementDay WHEN 'First' THEN 1 WHEN 'Second' THEN 2 WHEN 'Third' THEN 3 WHEN 'Fourth' THEN 4 WHEN 'Fith' THEN 5 END
	)
	--dylan 20191108 ensure only monthly intervals are left
	DELETE FROM @CalDay WHERE ID NOT IN
	(
		SELECT ID FROM @CalDay WHERE DATEDIFF(MONTH,@StartDate,CalDay) % @Increment = 0
	)	
	
END


UPDATE @CalDay 
SET Unavailable = 1,
UnavailableReason = UD.UnavailableReason 
FROM @CalDay C
LEFT JOIN (SELECT Calday, max(UnavailableReason) as [UnavailableReason]   FROM @UnavailableDay GROUP BY Calday) UD
	ON cast(C.CalDay as date) = cast(UD.CalDay  as date)
WHERE UD.Calday IS NOT NULL



/*************************************************************************************************************************************
STEP 4 : Shift any dates that are unavailable to the next available day
*************************************************************************************************************************************/
SET @i = (SELECT Min(ID) FROM @CalDay WHERE Unavailable =1)
WHILE (SELECT isnull(@i,0)) > 0 
BEGIN
	SET @TempDate = (Select Calday FROM @CalDay where ID = @i)
	WHILE @TempDate <= dateAdd(year,2,@EndDate)
	BEGIN
		--Loop until the next available day is found (up to 2 years in the future)
		SET @TempDate =dateadd(day,1,@TempDate)
		IF cast(@TempDate as date) not in (SELECT cast(Calday as date) FROM @CalDay UNION ALL Select cast(Calday as date) FROM @UnavailableDay )
		BEGIN
			INSERT INTO @CalDay (Calday, CaldayEnd, Unavailable, UnavailableReason )
			SELECT @TempDate , @TempDate, 0, 'Shifted from ' + convert(varchar,CalDay,103 ) FROM @CalDay WHERE ID = @i
			SET @TempDate = dateAdd(year,3,@EndDate)
		END
	END
	SET @i = (SELECT Min(ID) FROM @CalDay WHERE Unavailable =1 AND ID > isnull(@i,0))
END

/*************************************************************************************************************************************
STEP 5 : Remove any scheduled dates deleted by the user (from previous results of SP execution)
*************************************************************************************************************************************/


IF isnull(@ArrayOfLinesToDelete,'') <> '' 
BEGIN
	DELETE FROM @CalDay WHERE charindex(',' + Convert(varchar,ID) + ',', +',' + @ArrayOfLinesToDelete + ',' ,1) > 0
END



DELETE FROM Reminders where isnull(RecurringActionID,0) = @RecurringActionID 



/*************************************************************************************************************************************
STEP 5 : Populate the various tables based on the specified action type
*************************************************************************************************************************************/

		/*************************************************************************************************************************************/
		--Jobs
		/*************************************************************************************************************************************/

		--Clear out any existing incomplete jobs linked to this recurring action
		DELETE FROM Projects where RecurringActionID = @RecurringActionID and isnull(IsComplete,0) = 0  and isnull(ProjectID,0) not in
		(
			SELECT ISNULL(ProjectID,-1) FROM 
			(
				SELECT ProjectID FROM AccMANUFACTURE 
				UNION ALL
				SELECT ProjectID FROM AccStockControl 
				UNION ALL
				SELECT ProjectID FROM BILLING_MASTER 
				UNION ALL
				SELECT ProjectID FROM CREDITOR_MASTER 
				UNION ALL
				SELECT ProjectID FROM DEBTOR_MASTER 
				UNION ALL
				SELECT ProjectID FROM EXPENDITURE_MASTER 
				UNION ALL
				SELECT ProjectID FROM LEDGER_ADJUST_DETAIL  
				UNION ALL
				SELECT ProjectID FROM CASH_TRANSACTION_DETAIL 
				UNION ALL
				SELECT ProjectID FROM Timesheet
				UNION ALL
				SELECT ProjectID FROM TimesheetBilling 
				UNION ALL
				SELECT ProjectID FROM AccGL 
			) A
		)
		--Create multiple Jobs
		INSERT INTO Projects (EntityID, EntityContactID, ProjectName, DateStart, DateEnd, ProjectTypeID, DateAdded, ProjectStateID, IsJob, DivID, DateModified, ModifiedBy, ProjectNum, CustomerDueDate, JobDepartmentID , RecurringActionID , ProjectNotes)
		SELECT  RA.EntityID, RA.EntityContactID, RA.[Subject],  C.CalDay, C.CalDayEnd, null as [ProjectTypeID], RA.DateAdded, PS.LookupID, 1 as [IsJob], isnull(U.DefaultdivisionID, S.Departmentid), GETDATE(), RA.addedbyid , '' as [ProjectNum], C.Calday as [CustomerDueDate], S.JobDepartment, RA.RecurringActionID, RA.Descr
		FROM RecurringActions RA
		LEFT JOIN (SELECT LookupID FROM Lookup WHERE Class = 'ProjectState' AND [Value] like 'New') PS
			ON PS.LookupID is not null
		LEFT JOIN (SELECT UserID, DefaultdivisionID, StaffID  FROM Users) U
			ON RA.ActionForID = U.UserID 
		LEFT JOIN (SELECT StaffID,DepartmentID, JobDepartment  FROM Staff  ) S
			ON U.StaffID = S.StaffID 
		CROSS JOIN (SELECT * FROM  @CalDay) C
		WHERE RecurringActionID = @RecurringActionID
		AND ActionType like 'Job'
		AND @PreviewOnly = 0

		/*************************************************************************************************************************************/
		--Call Logs
		/*************************************************************************************************************************************/

		--Clear out any existing incomplete Call Logs linked to this recurring action
		DELETE FROM CallLog where RecurringActionID = @RecurringActionID and isnull(IsComplete,0) = 0 

		--Create multiple Call Logs
		INSERT INTO CallLog (CallCreatorID, CallDate, EntityContactID, DivID, UserID, CallDescription, Notes, ApptDate, ContactMethodID, CallOriginID, CallSubject, AdvCall, CallDirection, isComplete,Enddate, [Date], RecurringActionID)
		SELECT  RA.addedbyid,C.CalDay, RA.EntityContactID,  isnull(U.DefaultdivisionID, S.Departmentid), U.UserID, RA.Subject, RA.Descr, C.CalDay, null as [ContactMethodID], 
		null as [CallOriginID], RA.Subject, 1 as [AdvCall],'Outgoing', 0 as [IsComplete], C.CalDayEnd , C.CalDay, RA.RecurringActionID 
		FROM RecurringActions RA
		LEFT JOIN (SELECT StaffID,DepartmentID, JobDepartment  FROM Staff  ) S
			ON RA.ActionForID = S.StaffID 
		LEFT JOIN (SELECT UserID, DefaultdivisionID, StaffID  FROM Users) U
			ON S.StaffID = U.StaffID
		CROSS JOIN (SELECT * FROM  @CalDay) C
		WHERE RecurringActionID = @RecurringActionID
		AND ActionType like 'Call'
		AND @PreviewOnly = 0


		/*************************************************************************************************************************************/
		--Appointments
		/*************************************************************************************************************************************/

		--Clear out any existing incomplete Appointments linked to this recurring action
		DELETE FROM AppointmentContacts where apptID in (SELECT AppointmentID from Appointment where RecurringActionID = @RecurringActionID and isnull(Held,0) = 0 and isnull(NotHeld,0) = 0 and isnull(Cancelled,0) = 0)
		DELETE FROM Appointment where RecurringActionID = @RecurringActionID and isnull(Held,0) = 0 and isnull(NotHeld,0) = 0 and isnull(Cancelled,0) = 0 

		--Create multiple Appointments
		INSERT INTO Appointment (EntityID, EntityContactID, Date, EndDate, ActualStartDate, ActualEndDate, IsAllDayAppt, Subject, Notes, RemindBeforeMins, CreateUserID, ForUserID, userid, RecurringActionID,Location,CreatedDate,AppointmentType)

		SELECT  RA.EntityID, RA.EntityContactID, C.CalDay, C.CalDayEnd, C.CalDay, C.CalDayEnd, 0 as [IsAllDayAppt], RA.Subject, RA.Descr , 15, ra.addedbyid, U.UserID, U.UserID, RA.RecurringActionID,RA.[Location],RA.DateAdded,RA.TypeID
		FROM RecurringActions RA
		LEFT JOIN (SELECT StaffID,DepartmentID, JobDepartment  FROM Staff  ) S
			ON RA.ActionForID = S.StaffID 
		LEFT JOIN (SELECT UserID, DefaultdivisionID, StaffID  FROM Users) U
			ON S.StaffID = U.StaffID 
		CROSS JOIN (SELECT * FROM  @CalDay) C
		WHERE RecurringActionID = @RecurringActionID
		AND ActionType like 'Appointment'
		AND @PreviewOnly = 0

		INSERT INTO AppointmentContacts (EntityContactID , apptID)
		SELECT EntityContactID, AppointmentID
		FROM Appointment 
		where RecurringActionID = @RecurringActionID
		AND @PreviewOnly = 0



		/*************************************************************************************************************************************/
		--Actions
		/*************************************************************************************************************************************/

		--Clear out any existing incomplete Actions linked to this recurring action
		DELETE FROM Activity where RecurringActionID = @RecurringActionID and isnull(isComplete,0) = 0 

		DECLARE @ActionGroupID as int
		DECLARE @ActionStatusID as int

		set @ActionGroupID = Convert(int,ISNULL((select SettingValue from SystemSetting where SettingName = 'DEFAULT_ACTION_GROUP'),'0'))
		set @ActionStatusID = Convert(int,ISNULL((select SettingValue from SystemSetting where SettingName = 'DEFAULT_ACTION_STATUS'),'0'))


		--Create multiple Actions
		INSERT INTO Activity(AddedByID, DivID, DateAdded, EntityContactID, Comments, DateAction, DateNextAction, UserID, EntityID, RecurringActionID, NotifyUserIDs, isComplete,ActionSectionID,ActivityOutcomeID) 
		SELECT  ra.addedbyid,  isnull(U.DefaultdivisionID, S.Departmentid), RA.Dateadded, RA.EntityContactID, RA.Descr, C.CalDay, C.Calday, U.UserID, RA.EntityID, RA.RecurringActionID, U.UserID, 0 as [IsComplete], @ActionGroupID, @ActionStatusID
		FROM RecurringActions RA
		LEFT JOIN (SELECT StaffID,DepartmentID, JobDepartment  FROM Staff  ) S
			ON RA.ActionForID = S.StaffID 
		LEFT JOIN (SELECT UserID, DefaultdivisionID, StaffID  FROM Users) U
			ON S.StaffID = U.StaffID 
		CROSS JOIN (SELECT *  FROM  @CalDay) C
		WHERE RecurringActionID = @RecurringActionID
		AND ActionType like 'Action'
		AND @PreviewOnly = 0

		INSERT INTO ActivityAssignee(ActivityID , AssigneeID)
		SELECT ActivityID, UserID
		FROM Activity 
		where RecurringActionID = @RecurringActionID
		AND @PreviewOnly = 0

		/*************************************************************************************************************************************/

		--Create the reminders
		INSERT INTO Reminders(ReminderDate, MinsBeforeRemind, UserID, CreatedBy, Subject, CreatedFromForm, CreatedFromID, RecurringActionID)
		SELECT Det.[Date], 15, RA.ActionForID, RA.addedbyid, 
		RA.ActionType + ' Reminder: ' + isnull(E.Company ,'') + isnull( ' - ' + EC.Firstname + ' ' + EC.Surname,'') as [Subject],
		det.Form  as [CreatedFromFrom], Det.ID  as [CreatedFromID], 
		RA.RecurringActionID 
		FROM RecurringActions RA
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
			ON RA.EntityID = E.EntityID 
		LEFT JOIN (SELECT EntityContactId, Firstname, Surname FROM EntityContact) EC
			ON RA.EntityContactID = EC.EntityContactID 
		CROSS JOIN (
					SELECT ProjectID as [ID], CustomerDueDate as [Date], 'frmJobDetails' as [Form] FROM Projects where RecurringActionID = @RecurringActionID
					UNION ALL
					SELECT CallLogID, CallDate, 'frmLogCallAdv'  FROM CallLog  where RecurringActionID = @RecurringActionID
					UNION ALL
					SELECT AppointmentID, [Date], 'frmApptDetails'  FROM Appointment  where RecurringActionID = @RecurringActionID
					UNION ALL
					SELECT ActivityID, DateAction  , 'frmActivityDetails' FROM Activity   where RecurringActionID = @RecurringActionID
					) Det
		WHERE RecurringActionID = @RecurringActionID 
		AND @PreviewOnly = 0

/*************************************************************************************************************************************
STEP 6 : Return the activity dates 
************************************************************************************************************************************/

SELECT 
ID,
CASE DATEPART(dw,CalDay) 
	WHEN  1 THEN 'Sunday'
	WHEN  2 THEN 'Monday'
	WHEN  3 THEN 'Tuesday'
	WHEN  4 THEN 'Wednesday'
	WHEN  5 THEN 'Thursday'
	WHEN  6 THEN 'Friday'
	WHEN  7 THEN 'Saturday' 
END + ' ' + convert(varchar,CAST(CalDay as DATE),106) as [CalDay],
CASE DATEPART(dw,[CalDayEnd]) 
	WHEN  1 THEN 'Sunday'
	WHEN  2 THEN 'Monday'
	WHEN  3 THEN 'Tuesday'
	WHEN  4 THEN 'Wednesday'
	WHEN  5 THEN 'Thursday'
	WHEN  6 THEN 'Friday'
	WHEN  7 THEN 'Saturday' 
END + ' ' + convert(varchar,CAST(CalDayEnd as DATE),106) as [CalDayEnd],
CASE isnull(Unavailable,0) WHEN 0 THEN 'Available' ELSE 'Unavailable' END as [Status],
UnavailableReason as [Reason]
FROM @CalDay  C
WHERE 
(@PreviewOnly = 1)
OR 
(@PreviewOnly = 0 AND Unavailable = 0)
ORDER BY C.CalDay
GO