SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_UtilizationChartMonth]( @UserID nvarchar(max), @StartDate datetime,@EndDate datetime)
AS

--Created By	:	???
--Date Created	:	???
--Modified By	:	Hal Fynn
--Last Modified	:	2020/01/15 07:55


/*
DECLARE @UserID as nvarchar(max) = 114
DECLARE @StartDate as datetime = '2018/08/01'
DECLARE @EndDate as datetime = '2018/09/30'
*/


SET @StartDate = convert(varchar,@StartDate,111) + ' 00:00:00'
SET @EndDate = convert(varchar,@EndDate,111) + ' 23:59:59'


DECLARE @WorkHoursPerMonth as TABLE
(
WHYearMonth Datetime,
WorkHours Float
)
INSERT INTO @WorkHoursPerMonth
SELECT distinct convert(varchar,year(TimesheetDate)) + '/' + convert(varchar,month(TimesheetDate)) +'/01',0 FROM Timesheet where DeveloperID = @userID AND TimesheetDate BETWEEN @StartDate AND @EndDate

UPDATE @WorkHoursPerMonth
--SET WorkHours =  dbo.fn_GetWorkHours( @UserID, WHYearMonth, dateadd(second,-1,dateadd(month,1,WHYearMonth)) )
SET WorkHours =  dbo.fn_GetWorkHours( @UserID, @StartDate, @EndDate )
FROM @WorkHoursPerMonth


--utilization chart with leave month
SELECT
       SUM(CASE WHEN DA.BillingStatusID = 0  THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END) AS [Billable],
       SUM(CASE WHEN DA.BillingStatusID <> 0 AND isnull(L.Value,'')  NOT  LIKE '%Leave%'  THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END)  AS [NonBillable],
       SUM(CASE WHEN DA.BillingStatusID <> 0 AND isnull(L.Value,'') LIKE '%Leave%' THEN DateDiff(n, DA.[Date], DA.EndDate) /60.00 ELSE 0 END) AS [Leave],
	   CASE WHEN sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00) >  (isnull(WHPM.WorkHours,0)) THEN 0 ELSE (isnull(WHPM.WorkHours,0)) -  sum(DateDiff(n, DA.[Date], DA.EndDate) /60.00)  END as [NotCaptured]
	   ,WHPM.WorkHours 
FROM (
                     --Timesheets not yet authorised
                     SELECT ForUserID, ProjectID, ModuleID,DevApptStatus,[Date],EndDate,EntityID,Notes,[Subject],DA.GeneralDescription, null as [OverrideRate], isnull(T.NeedInvoice,0) as [BillingStatusID], 1 as [LineStatusID]
                     FROM DevAppointment DA
                     LEFT JOIN (SELECT TimesheetID, DevApptID, NeedInvoice FROM Timesheet) T
                           ON DA.DevApptID = T.DevApptID
                     WHERE isnull(T.TimesheetID,0) NOT in (SELECT TimesheetID FROM TimesheetBilling)                   
                     UNION ALL
                     --Timesheets already authorised
                     SELECT UserID, ProjectID, ModuleID, null as [DevapptStatus], Timesheetdate, dateadd(n,TotalHours * 60.00 ,Timesheetdate),EntityID, Notes, [Subject], ClientRef , overriderate,isnull(BillingStatusID,0),isnull(LineStatusID,1)
                     FROM TimesheetBilling
              ) DA
LEFT JOIN Modules M
       ON isnull(M.ModuleID,0) = isnull(DA.ModuleID,0)
LEFT JOIN Lookup L
       ON isnull(L.LookupID,0) = isnull(M.TimesheetReportCatID,0)
CROSS JOIN (SELECT Sum(WorkHours) as [WorkHours] FROM @WorkHoursPerMonth) WHPM		
WHERE CharIndex(',' + convert(varchar, isnull(DA.forUserID,0)) +',' ,  ',' + @UserID + ',') > 0 
AND  DA.[Date] BETWEEN  @Startdate AND @EndDate
GROUP BY  WHPM.WorkHours
GO