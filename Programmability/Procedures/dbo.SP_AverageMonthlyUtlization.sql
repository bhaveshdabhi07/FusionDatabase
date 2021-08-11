SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


 


CREATE Procedure [dbo].[SP_AverageMonthlyUtlization](@UserID nvarchar(max),@StartDate datetime,@EndDate datetime)
AS

--Created By	:	???
--Date Created	:	???
--Modified By	:	Hal Fynn
--Last Modified	:	2020/01/15 07:47

SET @StartDate =  convert(varchar,year(@StartDate)) + '/' + convert(varchar,month(@StartDate)) +'/01 00:00:00'
SET @EndDate = dateadd(Month,1,@EndDate)
SET @EndDate =  convert(varchar,year(@EndDate)) + '/' + convert(varchar,month(@EndDate)) +'/01 00:00:00'

DECLARE @WorkHoursPerMonth as TABLE
(
WHYearMonth Datetime,
WorkHours Float
)
INSERT INTO @WorkHoursPerMonth
SELECT distinct convert(varchar,year(TimesheetDate)) + '/' + convert(varchar,month(TimesheetDate)) +'/01',0 FROM Timesheet where DeveloperID = @userID AND TimesheetDate BETWEEN @StartDate AND @EndDate

UPDATE @WorkHoursPerMonth
SET WorkHours =  dbo.fn_GetWorkHours( @UserID, WHYearMonth, dateadd(second,-1,dateadd(month,1,WHYearMonth)) )
FROM @WorkHoursPerMonth

 

SELECT 
T.[Month],
CAST(CASE WHEN T.WorkHours <> 0 THEN (T.BillableHours / T.WorkHours) * 100.00  ELSE 0.00 END as money) as [Value]
FROM 
(
	SELECT 
	FORMAT(DA.[Date],'MMMM') +'-' + convert(varchar,Year(DA.[Date]))   as [Month],
	SUM(CASE WHEN (isnull(DA.BillingStatusID,0) = 0 ) OR (MRC.Value Like '%leave%' AND (M.ModuleName Like '%Annual%' OR M.ModuleName like '%Parent%' OR M.ModuleName like '%Maternity%' OR M.ModuleName like '%Adoption%'  OR M.ModuleName like '%commissioning%'  OR M.ModuleName like '%IOD%'  OR M.ModuleName like '%Injury%'  )) THEN    DA.HoursDone ELSE  0 END ) as [BillableHours],
	isnull(WHPM.WorkHours,0) as [WorkHours],
	year(DA.[Date]) as [OrdDateYear],
	month(DA.[Date]) as [OrdDateMonth]
	FROM (
		--Timesheets not yet authorised
		SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date], T.HoursDone,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
		FROM DevAppointment DA
		LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice, HoursDone  FROM Timesheet) T
			ON DA.DevApptID = T.DevApptID
		WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)                  
		AND DA.[Date] BETWEEN @StartDate AND @EndDate 
		AND DA.ForUserId = @UserID 

		UNION ALL
		--Timesheets already authorised
		SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate,TotalHours ,EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
		FROM TimesheetBilling TB
		WHERE  TB.[TimesheetDate] BETWEEN @StartDate AND @EndDate 
		AND TB.UserID = @UserID 
	) DA
	LEFT JOIN Modules M 
		ON	DA.ModuleID  = M.ModuleID
	LEFT JOIN Lookup MRC
		ON M.TimesheetReportCatID = MRC.LookupID 
	LEFT JOIN (SELECT * FROM @WorkHoursPerMonth) WHPM
		ON year(DA.[Date]) = year(WHPM.WHYearMonth) AND Month(DA.[Date]) = Month(WHPM.WHYearMonth)
	GROUP BY  FORMAT(DA.[Date],'MMMM') +'-' + convert(varchar,Year(DA.[Date])) ,year(DA.[Date]),month(DA.[Date]),isnull(WHPM.WorkHours,0) 
) T
ORDER BY [OrdDateYear],[OrdDateMonth]
GO