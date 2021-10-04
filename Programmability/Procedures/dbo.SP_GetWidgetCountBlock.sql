SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GetWidgetCountBlock] (
@UserID nvarchar(max),
@WidgetName varchar(5000),
@StartDate datetime,
@EndDate datetime,
@DivisionID nvarchar(max),
@BusinessUnit nvarchar(max),
@ReportCategoryID nvarchar(max)
)

AS

--Created by	:	Bhavesh Dabhi
--Date created	:	2018/11/26 16:20
--Modified by	:	Freddy Schlechter
--Date modified	:	2020/06/29 17:00
--Comments		:	Added Report Category Filter


BEGIN

DECLARE @WonStatus int = (Select Convert(int,SettingValue) From SystemSetting Where SettingName = 'DEAL_WON_STATUS')

DECLARE @LostStatus int = (Select Convert(int,SettingValue) From SystemSetting Where SettingName = 'DEAL_LOST_STATUS')

declare @widget varchar(5000)
set @widget = (select WidgetName from SystemWidget where Label = @WidgetName)

IF(@WidgetName = 'TotalAnnualLeave')
BEGIN
	declare @Annual float
	
	select @Annual = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
	left join (select UserID,StaffID from Users) U
	ON l.UserID = U.StaffID
	left join Staff s ON s.StaffID = l.UserID
	where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Annual') AND
	(CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	Select @widget as Name, Convert(decimal(18,2),@Annual) as [Value], null as [UserName],null as [Total]

END
ELSE IF(@WidgetName = 'TotalSickLeave')
BEGIN
	declare @Sick float
	select @Sick = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
	left join (select UserID,StaffID from Users) U
	ON l.UserID = U.StaffID
	left join Staff s ON s.StaffID = l.UserID
	where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Sick') AND 
	(CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	Select @widget as Name, Convert(decimal(18,2),@Sick) as [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'TotalFamilyLeave')
BEGIN
	declare @Family float
	select @Family = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
	left join (select UserID,StaffID from Users) U
	ON l.UserID = U.StaffID
	left join Staff s ON s.StaffID = l.UserID
	where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Family Responsibility') AND
	(CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	Select @widget as Name, Convert(decimal(18,2),@Family) as [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'TotalStudyLeave')
BEGIN
	declare @Study float
	select @Study = ISNULL(SUM(NoDaysTaken),0) from Leave l join LeaveType lt on l.LeaveTypeID = lt.LeaveTypeID
	left join (select UserID,StaffID from Users) U
	ON l.UserID = U.StaffID
	left join Staff s ON s.StaffID = l.UserID
	where l.IsRequested = 1 AND (l.IsRejected is null OR l.IsRejected != 1) AND l.LeaveTypeID = ( select LeaveTypeID from LeaveType where  LeaveType = 'Study') AND
	(CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @UserID + ',') > 0) 
	AND CAST(l.StartDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) AND CAST(l.EndDate AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	Select @widget as Name, Convert(decimal(18,2),@Study) as [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'TotalTimeThisWeek')
BEGIN
	DECLARE @weektotal decimal
	/* Timesheet Month Total */
	set @weektotal=(select sum(HoursDone) from Timesheet where (CharIndex(',' + convert(varchar, DeveloperID) +',' ,  ',' + @UserID + ',') > 0)  
	 AND TimesheetDate >= dateadd(day, 1-datepart(dw, getdate()), CONVERT(date,getdate())) 
	AND TimesheetDate <  dateadd(day, 8-datepart(dw, getdate()), CONVERT(date,getdate())))
	select @widget as Name, Convert(decimal(18,2),ISNULL(@weektotal,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'TotalTimeThisMonth')
BEGIN
	DECLARE @monthtotal decimal 
	set @monthtotal=(select sum(HoursDone) from Timesheet where  (CharIndex(',' + convert(varchar, DeveloperID) +',' ,  ',' + @UserID + ',') > 0)  and month(TimesheetDate) = month(GETDATE()) and year(TimesheetDate) = year(GETDATE()))
	select  @widget as Name, Convert(decimal(18,2),ISNULL(@monthtotal,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'TotalTimeThisYear')
BEGIN
	DECLARE @yeartotal decimal 
	set @yeartotal=(select sum(HoursDone) from Timesheet where (CharIndex(',' + convert(varchar, DeveloperID) +',' ,  ',' + @UserID + ',') > 0)  and year(TimesheetDate) = year(GETDATE()))
	select  @widget as Name, Convert(decimal(18,2),ISNULL(@yeartotal,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'ClaimNotSubmitted')
BEGIN
	DECLARE @notsubmitted decimal 
	set @notsubmitted=(select COUNT(*) from EXPENDITURE_MASTER where (CharIndex(',' + convert(varchar, CreatedBy) +',' ,  ',' + @UserID + ',') > 0)  AND DocType = 'Expense Claim' AND LOWER(DocStatus) = 'not submitted'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
	select  @widget as Name,  Convert(decimal(18,2),ISNULL(@notsubmitted,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'PendingClaim')
BEGIN
	DECLARE @pendingclaim decimal 
	set @pendingclaim=(select COUNT(*) from EXPENDITURE_MASTER where (CharIndex(',' + convert(varchar, CreatedBy) +',' ,  ',' + @UserID + ',') > 0)  AND DocType = 'Expense Claim' AND LOWER(DocStatus) = 'pending'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
	select  @widget as Name,  Convert(decimal(18,2),ISNULL(@pendingclaim,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'ApprovedClaim')
BEGIN
	DECLARE @approvedclaim decimal 
	set @approvedclaim=(select COUNT(*) from EXPENDITURE_MASTER where (CharIndex(',' + convert(varchar, CreatedBy) +',' ,  ',' + @UserID + ',') > 0)  AND DocType = 'Expense Claim' AND LOWER(DocStatus) = 'approved'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
	select  @widget as Name,  Convert(decimal(18,2),ISNULL(@approvedclaim,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'ApprovedClaimValue')
BEGIN
	DECLARE @approvedclaimvalue decimal 
	set @approvedclaimvalue=(select SUM((CASE When Tax > 0 THEN (CostPriceEx * ((100 + Tax) / 100)) ELSE CostPriceEx END) * Qty) from EXPENDITURE_MASTER where (CharIndex(',' + convert(varchar, CreatedBy) +',' ,  ',' + @UserID + ',') > 0)  AND DocType = 'Expense Claim'  AND LOWER(DocStatus) = 'approved'
	AND CAST(DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE))
	select  @widget as Name,  Convert(decimal(18,2),ISNULL(@approvedclaimvalue,0)) AS [Value], null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'LatestQuote')
BEGIN
	DECLARE @LatestQuote decimal 
	DECLARE @username varchar(50) 
	select @LatestQuote = TotalIncl, @username = FirstName + ' '+Surname  from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) order by DateCompleted
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@LatestQuote,0)) AS [Value], @username as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'MostRecentWonQuote')
BEGIN
	DECLARE @RecentQuote decimal 
	DECLARE @username1 varchar(50) 
	select @RecentQuote = TotalIncl, @username1 = FirstName + ' '+Surname  from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) AND DocStatus = 'Accepted' order by DateCompleted
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@RecentQuote,0)) AS [Value], @username1 as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'MostRecentLostQuote')
BEGIN
	DECLARE @RecentLostQuote decimal 
	DECLARE @username2 varchar(50) 
	select @RecentLostQuote = TotalIncl, @username2 = FirstName + ' '+Surname  from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) AND DocStatus = 'Rejected' order by DateCompleted
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@RecentLostQuote,0)) AS [Value], @username2 as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'QuotesToday')
BEGIN
	DECLARE @QuoteToday int 
	DECLARE @QuoteTodayVal decimal 
	select @QuoteTodayVal = SUM(TotalIncl),@QuoteToday = ISNULL(COUNT(*),0) from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) AND CAST(DateCreated as Date) = CAST(GETDATE() as Date)
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@QuoteTodayVal,0)) AS [Value], null as [UserName], Convert(float,@QuoteToday) as [Total]
END
ELSE IF(@WidgetName = 'QuotesThisWeek')
BEGIN
	DECLARE @QuoteWeek int 
	DECLARE @QuoteWeekVal decimal 
	select @QuoteWeekVal = SUM(TotalIncl),@QuoteWeek = ISNULL(COUNT(*),0) from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) AND
	DateCreated >= dateadd(day, 1-datepart(dw, getdate()), CONVERT(date,getdate())) 
	AND DateCreated <  dateadd(day, 8-datepart(dw, getdate()), CONVERT(date,getdate()))
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@QuoteWeekVal,0)) AS [Value], null as [UserName], Convert(float,@QuoteWeek) as [Total]
END
ELSE IF(@WidgetName = 'QuotesThisMonth')
BEGIN
	DECLARE @QuoteMonth int 
	DECLARE @QuotemonthVal decimal 
	select @QuotemonthVal = SUM(TotalIncl),@QuoteMonth = ISNULL(COUNT(*),0) from V_QUOTE_LIST where (CharIndex(',' + convert(varchar,SalesRepID) +',' ,  ',' + @UserID + ',') > 0)  AND (@DivisionID is null OR (CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)) AND
	month(DateCreated) = month(GETDATE()) and year(DateCreated) = year(GETDATE())
	select @widget as Name,  Convert(decimal(18,2),ISNULL(@QuotemonthVal,0)) AS [Value], null as [UserName], Convert(float,@QuoteMonth) as [Total]
END
ELSE IF(@WidgetName = 'AverageTimePerAppointmentvisit')
BEGIN
DECLARE @AVGApptTime decimal 
select @AVGApptTime = ROUND(CAST(SUM(ISNULL(DATEDIFF(Hour,A.ActualStartDate, A.ActualEndDate),0)) AS FLOAT) / CAST(COUNT(A.AppointmentID) AS FLOAT),2)
FROM Appointment A where (CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0)
select @widget as Name, Convert(decimal(18,2),ISNULL(@AVGApptTime,0)) AS [Value],null as [UserName],null as [Total]
END
ELSE IF(@WidgetName = 'AverageVisitPerDay')
BEGIN
DECLARE @ApptCountThisMonth decimal
DECLARE @ApptCountPrevMonth decimal 
DECLARE @MonthFirstDate datetime
DECLARE @PrevMonthFirstDate datetime
DECLARE @PrevMonthLastDate datetime
DECLARE @TotalDaysPrevMonth int
DECLARE @TotalDaysCurrentMonth int
set @PrevMonthFirstDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE())-1, 0)
set @PrevMonthLastDate = DATEADD(MONTH, DATEDIFF(MONTH, -1, GETDATE())-1, -1) 
set @MonthFirstDate = DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)

set @TotalDaysPrevMonth = DATEDIFF(day, DATEADD(month, DATEDIFF(month, 0, @PrevMonthLastDate), 0), @PrevMonthLastDate) + 1 
     - DATEDIFF(week, DATEADD(month, DATEDIFF(month, 0, @PrevMonthLastDate), 0), @PrevMonthLastDate) * 2
     - (CASE WHEN DATENAME(WEEKDAY, DATEADD(month, DATEDIFF(month, 0, @PrevMonthLastDate), 0)) = 'Sunday'
          THEN 1 ELSE 0 END)
     - (CASE WHEN DATENAME(WEEKDAY, @PrevMonthLastDate) = 'Saturday'
          THEN 1 ELSE 0 END)

set @TotalDaysCurrentMonth = DATEDIFF(day, DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0), GETDATE()) + 1 
     - DATEDIFF(week, DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0), GETDATE()) * 2
     - (CASE WHEN DATENAME(WEEKDAY, DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)) = 'Sunday'
          THEN 1 ELSE 0 END)
     - (CASE WHEN DATENAME(WEEKDAY, GETDATE()) = 'Saturday'
          THEN 1 ELSE 0 END)

select @ApptCountThisMonth = ROUND(CAST(COUNT(A.AppointmentID) AS FLOAT),2)
FROM Appointment A where CAST(A.ActualStartDate as DATE) >= CAST(@MonthFirstDate as DATE) AND CAST(A.ActualStartDate as DATE) <= CAST(GETDATE() as DATE) AND
(CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0)

select @ApptCountPrevMonth = ROUND(CAST(COUNT(A.AppointmentID) AS FLOAT),2)
FROM Appointment A where CAST(A.ActualStartDate as DATE) >= CAST(@PrevMonthFirstDate as DATE) AND CAST(A.ActualStartDate as DATE) <= CAST(@PrevMonthLastDate as DATE) AND
(CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0)

select @widget as Name, 
Convert(decimal(18,2),ROUND(CAST(@ApptCountThisMonth / @TotalDaysCurrentMonth AS FLOAT),2)) AS [Value],
(CASE WHEN ROUND(CAST(@ApptCountPrevMonth / @TotalDaysPrevMonth AS FLOAT),2) > ROUND(CAST(@ApptCountThisMonth / @TotalDaysCurrentMonth AS FLOAT),2) THEN 'Dec'
WHEN ROUND(CAST(@ApptCountPrevMonth / @TotalDaysPrevMonth AS FLOAT),2) < ROUND(CAST(@ApptCountThisMonth / @TotalDaysCurrentMonth AS FLOAT),2) THEN 'Inc'
ELSE '' END) as [UserName],
null as [Total]
END
ELSE IF(@WidgetName = 'AverageVisitPerWeek')
BEGIN
DECLARE @ApptCountThisWeek decimal
DECLARE @ApptCountPrevWeek decimal 
DECLARE @WeekFirstDate datetime
DECLARE @PrevWeekFirstDate datetime
DECLARE @PrevWeekLastDate datetime
DECLARE @TotalDaysCurrentWeek int
set @PrevWeekFirstDate = DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, -1, GETDATE())))
set @PrevWeekLastDate = DATEADD(wk, 0, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) 
set @WeekFirstDate = DATEADD(wk, 0, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, -1, GETDATE())))

set @TotalDaysCurrentWeek = (DATEDIFF(dd, DATEADD(wk, 0, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, -1, GETDATE()))), GETDATE()) + 1)

select @ApptCountThisWeek = ROUND(CAST(COUNT(A.AppointmentID) AS FLOAT),2)
FROM Appointment A where CAST(A.ActualStartDate as DATE) >= CAST(@WeekFirstDate as DATE) AND CAST(A.ActualStartDate as DATE) <= CAST(GETDATE() as DATE) AND
(CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0)

select @ApptCountPrevWeek = ROUND(CAST(COUNT(A.AppointmentID) AS FLOAT),2)
FROM Appointment A where CAST(A.ActualStartDate as DATE) >= CAST(@PrevWeekFirstDate as DATE) AND CAST(A.ActualStartDate as DATE) <= CAST(@PrevWeekLastDate as DATE) AND
(CharIndex(',' + convert(varchar,A.ForUserID) +',' ,  ',' + @UserID + ',') > 0)

select @widget as Name, 
Convert(decimal(18,2),ROUND(CAST(@ApptCountThisWeek / @TotalDaysCurrentWeek AS FLOAT),2)) AS [Value],
(CASE WHEN ROUND(CAST(@ApptCountPrevWeek / 7 AS FLOAT),2) > ROUND(CAST(@ApptCountThisWeek / @TotalDaysCurrentWeek AS FLOAT),2) THEN 'Dec'
WHEN ROUND(CAST(@ApptCountPrevWeek / 7 AS FLOAT),2) < ROUND(CAST(@ApptCountThisWeek / @TotalDaysCurrentWeek AS FLOAT),2) THEN 'Inc'
ELSE '' END) as [UserName],
null as [Total]
END
ELSE IF(@WidgetName in ('AverageMonthlyUtilization','CurrentMonthUtilization' ))
BEGIN	

		--Look at multiple months:			
		SET @StartDate =  convert(varchar,year(@StartDate)) + '/' + convert(varchar,month(@StartDate)) +'/01 00:00:00'
		SET @EndDate =  convert(varchar,year(dateadd(month,1,@EndDate))) + '/' + convert(varchar,month(dateadd(month,1,@EndDate))) +'/01 00:00:00'
		IF @WidgetName = 'CurrentMonthUtilization' 
		BEGIN
			--Only care about the current month, so set start and end dates:
			SET @StartDate = convert(varchar, Year(Getdate())) + '/'  + convert(varchar, Month(Getdate())) + '/01 00:00:00'
			SET @EndDate = dateadd(month, 1,@StartDate)
		END
		
		DECLARE @AVGMonthlyUtilization as decimal 

		DECLARE @WorkHoursPerMonth as TABLE
		(
		UserID int,
		WorkHours Float
		)
		INSERT INTO @WorkHoursPerMonth
		SELECT distinct  DeveloperID,0 
		FROM Timesheet 
		WHERE  TimesheetDate BETWEEN @StartDate AND @EndDate
		AND charindex( ','+ convert(varchar,DeveloperID) +',',  ',' + @userID  +',' ,0 ) > 0


		UPDATE @WorkHoursPerMonth
		SET WorkHours =  dbo.fn_GetWorkHours( UserID, @StartDate , dateadd(second,-1,@EndDate) )
		FROM @WorkHoursPerMonth
 
	
		SET @AVGMonthlyUtilization = (
										SELECT
										CASE WHEN isnull(WHPM.WorkHours,0) <> 0 THEN
											(SUM(CASE WHEN isnull(DA.BillingStatusID,0) = 0 OR (MRC.Value Like '%leave%' AND (M.ModuleName Like '%Annual%' OR M.ModuleName like '%Parent%' OR M.ModuleName like '%Maternity%' OR M.ModuleName like '%Adoption%'  OR M.ModuleName like '%commissioning%'  OR M.ModuleName like '%IOD%' OR M.ModuleName like '%Injury%')) THEN  isnull(DA.HoursDone,0) ELSE  0.00 END )  / isnull(WHPM.WorkHours,0)) * 100.00 
										ELSE 0.00 END
										FROM (
											--Timesheets not yet authorised
											SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date], T.HoursDone,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
											FROM DevAppointment DA
											LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice, HoursDone  FROM Timesheet) T
												ON DA.DevApptID = T.DevApptID
											WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)                  
											AND DA.[Date] BETWEEN @StartDate AND @EndDate 
											AND charindex( ','+ convert(varchar,DA.ForUserId) +',',  ',' + @userID  +',' ,0 ) > 0 

											UNION ALL
											--Timesheets already authorised
											SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate,TotalHours ,EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
											FROM TimesheetBilling TB
											WHERE  TB.[TimesheetDate] BETWEEN @StartDate AND @EndDate 
											AND charindex( ','+ convert(varchar,TB.UserID) +',',  ',' + @userID  +',' ,0 ) > 0
										) DA
										LEFT JOIN Modules M 
											ON	DA.ModuleID  = M.ModuleID
										LEFT JOIN Lookup MRC
											ON M.TimesheetReportCatID = MRC.LookupID 
										LEFT JOIN (SELECT * FROM @WorkHoursPerMonth) WHPM
											ON  DA.ForUserId = WHPM.UserID 
										GROUP BY isnull(WHPM.WorkHours,0) 
									)

		SELECT @widget as Name, Convert(decimal(18,2),ISNULL(@AVGMonthlyUtilization,0)) AS [Value],null as [UserName],null as [Total]
END

ELSE IF(@WidgetName = 'ExpiredTicketsCount')
BEGIN
DECLARE @CurrentTime as datetime = GetDate()
Select
--@widget
@widget as Name,
Convert(decimal(18,2),Count(*)) as Value,
NULL as UserName,
NULL as Total
From Tickets T
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Users U
ON T.userID = U.UserID
Left Join Lookup L
ON T.TicketType = L.LookupID
Left Join Lookup LS
ON T.tStatus = LS.LookupID
Left Join (SElect MAX(TicketID) as [TicketID], MAX(Date) as [Date], Max(CurrentStatus) as [CurrentStatus] From ticketStatus_log Group By TicketID) TSL
ON T.ticketID = TSL.TicketID AND TSL.CurrentStatus = LS.Value
Left Join UserReportCategories UR
ON U.USerId = UR.UserID
Where LS.Value NOT LIKE '%Complete%' AND LS.Value NOT LIKE '%Cancel%'
AND DATEDIFF(HOUR,TSL.Date,@CurrentTime) > LS.TimeToExpiry
AND LS.TimeToExpiry IS NOT NULL
AND TSL.Date IS NOT NULL
AND CAST(T.DateCaptured AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,T.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND (@ReportCategoryID IS NULL OR CharIndex(',' + convert(varchar,UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
AND (CharIndex(',' + convert(varchar, T.userID) +',' ,  ',' + @UserID + ',') > 0)
select @widget as Name, Convert(decimal(18,2),ISNULL(@AVGApptTime,0)) AS [Value],null as [UserName],null as [Total]
END
ELSE IF (@WidgetName = 'ProspectWinPercent')
BEGIN

DECLARE @Result as TABLE
(
    [Name] varchar(100),
    [Value] decimal(18,2),
    UserName varchar(max),
    [Total] float
)

Insert Into @Result ([Name], Value, UserName, Total)
Select @widget, 0, NULL, NULL

Update @Result
Set [Value] = ISNULL(B.[Value],0),
UserName = B.[UserName]
From (

Select 
    @widget as Name,
    ISNULL(CONVERT(decimal(18,2),ROUND(((CONVERT(decimal(18,2),A.[Count]) / CONVERT(decimal(18,2),A.Total)) * 100),2)),0) as [Value],
    null as [UserName],null as [Total]
From @Result R
Cross Join (
    Select 
        ISNULL(Count(*),0) as [Count],
        ISNULL(TOT.Total,0) as Total
        
    From LeadDetails LD
    --Left Join (Select MAX(StatusID) as StatusID, MAX([Date]) as [Date], ISNULL(LeadID,0) as LeadID From LeadStatusLog Where StatusID = @WonStatus Group By LeadID) LSL
    --ON LD.LeadID = LSL.LeadID
    Left Join Staff S
    ON LD.SalesConsID = S.StafFID
    Left Join Users U
    ON S.StaffID = U.StaffID
    Cross Join (Select ISNULL(COUNT(LeadID),0) as [Total] From LeadDetails LD Where LD.StatusID <> @WonStatus OR LD.StatusID <> @LostStatus AND LD.isDeal = 1) TOT
    Where LD.StatusID = @WonStatus AND LD.isDeal = 1
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
    AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
    AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
    AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
    Group By TOT.Total
    ) A
    ) B

Select * From @Result

END
ELSE IF (@WidgetName = 'AvgProspectDuration')
BEGIN

Select 
	@widget as Name,
	Convert(decimal(18,2),ISNULL(B.[TotalDiff] / [TotRecords],0)) AS [Value],null as [UserName],null as [Total]
From (
	Select 
		COUNT(A.LeadID) as [TotRecords],
		SUM([DateDiff]) as [TotalDiff]
	From (
			Select 
				LD.LeadID,
				DATEDIFF(day,WONL.Date,LD.DateCreated) as [DateDiff]
			From LeadDetails LD	
			Left Join (Select * From LeadStatusLog Where StatusID = @WonStatus) WONL
				ON LD.LeadID = WONL.LeadID
			Left Join Staff S
			ON LD.SalesConsID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			Where WONL.LeadID IS NOT NULL
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(WONL.[Date] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
			) A
	)B
END
ELSE IF (@WidgetName = 'NewProspectRate')
BEGIN

Select
	 @widget as Name, Convert(decimal(18,2),B.NewProspects) AS [Value],null as [UserName],null as [Total]
From (
	Select
		COUNT(LD.LeadID) as [NewProspects]
	From LeadDetails LD
	Left Join (
			Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
			Left Join Lookup L
			ON LSL.StatusID = L.LookupID
			Where L.Class = 'LeadStatus'
			Group By LeadID) A
	ON LD.LeadID = A.LeadID
	Left Join Staff S
	ON LD.SalesConsID = S.StaffID
	Left Join Users U
	ON S.StaffID = U.StaffID
	Where A.LeadID IS NULL
	AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
	AND CAST(LD.[DateCreated] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
	AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
	AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
	AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)) B
CROSS JOIN (Select Count(LeadID) as [Total] From LeadDetails LD Left Join Staff S ON LD.SalesConsID = S.StaffID Left Join Users U ON S.StaffID = U.StaffID Where isDeal = 1
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)) T
END
ELSE IF (@WidgetName = 'LeadsToProspectRatio')
BEGIN
Select 
	@widget as Name, 
	Convert(decimal(18,2),SUM(D.Total)) AS [Value],
	null as [UserName],
	Convert(float,SUM(D.Leads)) as [Total]
From (
		Select
			B.LEadID,
			B.Leads,
			C.DealID,
			ISNULL(C.Total,0) as [Total]
		From (
			Select
				LD.LeadID,
				COUNT(LD.LeadID) as [Leads]
			From LeadDetails LD
			Left Join (
					Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
					Left Join Lookup L
					ON LSL.StatusID = L.LookupID
					Where L.Class = 'LeadStatus'
					Group By LeadID) A
			ON LD.LeadID = A.LeadID
			Left Join Staff S
			ON LD.SalesConsID = S.StaffID
			Left Join Users U
			ON S.StaffID = U.StaffID
			Where A.LeadID IS NOT NULL
			AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
			AND CAST(LD.[DateCreated] AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
			AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
			AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
			AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
			Group By LD.LeadID) B
		Left JOIN (Select 
						LD.LeadID as [DealID],
						Count(A.LeadID) as [Total] 
					From LeadDetails LD 
					Left Join Staff S 
					ON LD.SalesConsID = S.StaffID 
					Left Join Users U 
					ON S.StaffID = U.StaffID 
					Left Join (Select MAX(StatusID) as StatusID, MAX(Date) as [Date], LeadID From LeadStatusLog LSL
								Left Join Lookup L
								ON LSL.StatusID = L.LookupID
								Where L.Class = 'DealStatus'
								Group By LeadID) A
					ON LD.LeadID = A.LeadID
					Where A.LeadID IS NOT NULL
					AND CharIndex(',' + convert(varchar,u.UserID) +',' ,  ',' + @UserID + ',') > 0
					AND CAST(LD.DateCreated AS DATE) between CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					AND (@DivisionID is null OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
					AND (@BusinessUnit is null OR CharIndex(',' + convert(varchar,S.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)
					AND (@ReportCategoryID is null OR CharIndex(',' + convert(varchar,U.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0)
					Group By LD.LeadID) C
		ON B.LeadID = C.[DealID]) D
END
END
GO