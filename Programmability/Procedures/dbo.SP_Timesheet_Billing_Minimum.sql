SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timesheet_Billing_Minimum]
(
	@Startdate datetime,
	@Enddate datetime
)

AS
---------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021-07-06

---------------------------------

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

/*
DECLARE @StartDate as Datetime
DECLARE @EndDate as Datetime
SET @Startdate = '2021/06/01 00:00:00'
SET @Enddate =  '2021/06/30 23:59:59'
*/
DECLARE @CurrentDate as Datetime
SET @Enddate = DATEADD(day,1,@EndDate)

--Create a calendar to use to calculate the days (ignore public holidays)
DECLARE @Calendar TABLE
(
Calday datetime,
WorkDay int
)

SET @CurrentDate = @StartDate
WHILE @CurrentDate <= @EndDate
BEGIN
	INSERT INTO @Calendar (CalDay)
	SELECT @CurrentDate 
	SET @CurrentDate = dateadd(d, 1, @CurrentDate)
END


--Get the hours worked for each staff member during the date range
DECLARE @Temp TABLE
(
[StaffID] int,
[isContract] bit,
isPermanent bit,
IsOther bit,
Division varchar(200),
[BusUnit] Varchar(200),
[Name] varchar(200),
StaffNum varchar(200),
[isActive] bit,
[DateEmployed] datetime,
[EndDate] datetime,
[HrsPerDay]  decimal(18,2),
[Hrs] decimal(18,2),
[TSHrs] decimal(18,2),
[TSBillableHrs] decimal(18,2),
[TSNonBillableHrs] decimal(18,2),
[TSTimeOffHrs] decimal(18,2)
)
INSERT INTO @Temp ([StaffID],[isContract],isPermanent,IsOther,[Division],[BusUnit],[Name],[StaffNum],[isActive],[DateEmployed],[EndDate],[HrsPerDay],[Hrs])
SELECT 
S.StaffID, 
S.isContract, 
S.ispermanent,
S.isOther,
LDIV.Value as [Division],
ISNULL(LBU.Value,'Not Assigned'), 
ISNULL(S.Firstname,'') + ' '+  ISNULL(S.Surname,'') as [Name],
ISNULL(S.StaffNum,'') as [StaffNum],
S.isActive,
S.DateEmployed,
CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END AS [EndDate],
ISNULL(LPD.HoursPerDay,8) AS [HrsPerDay],
SUM(ISNULL(LPD.HoursPerDay,8)) AS [Hrs]
FROM Staff S
LEFT JOIN (SELECT LeavedefaultID, HoursPerDay, WorkDays FROM LeaveProfileDetails) LPD
	ON S.LeaveProfileID = LPD.LeavedefaultID
LEFT JOIN @Calendar C
	ON CHARINDEX(CONVERT(VARCHAR,DATEPART(dw, C.Calday)), ISNULL(LPD.WorkDays, '2,3,4,5,6') ) > 0
LEFT JOIN Lookup LBU 
	ON S.JobDepartment = LBU.LookupID
LEFT JOIN Lookup LDIV
	ON S.Departmentid = LDIV.LookupID
WHERE 
C.Calday >= S.DateEmployed
AND C.Calday <= (CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE @EndDate END) 
GROUP BY S.StaffID, S.isContract, S.ispermanent, S.IsOther, LDIV.VAlue, S.StaffNum, LBU.Value, ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''), S.isActive,
S.isContract, S.DateEmployed, CASE WHEN ISNULL(S.isActive,0) = 0 THEN S.TerminationDate ELSE NULL END,
ISNULL(LPD.HoursPerDay, 8)

--Get the actual timesheet hours logged
UPDATE @Temp
SET TSHrs = DA.[TSHours],
TSBillableHrs = DA.[TSBillableHours],
TSNonBillableHrs = DA.[TSNonBillableHours],
TSTimeOffHrs = DA.[TSTimeOffHours]
FROM @Temp T
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON T.StaffID = U.StaffID
LEFT JOIN (

			SELECT 
			userID, 
			round(sum(isnull(TSHours,0)),2) as [TSHours],
			round(sum(CASE WHEN BillingStatusID = 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSBillableHours],
			round(sum(CASE WHEN BillingStatusID <> 0 THEN isnull(TSHours,0) ELSE 0 END),2) as [TSNonBillableHours],
			round(sum(CASE WHEN [ModuleReportType] Like '%Leave%' THEN isnull(TSHours,0) ELSE 0 END),2) as [TSTimeOffHours]
			FROM (			
				SELECT T.UserID, [TSHours],T.BillingStatusID, MTRC.value as [ModuleReportType] FROM (		
					--Timesheets not yet authorised
					SELECT T1.DeveloperID as [UserID], T1.ProjectID, T1.ModuleID, T1.DevApptID, T1.Timesheetdate,
					isnull(HoursDone,0) as [TSHours], isnull(NeedInvoice,0) as [BillingStatusID]
					FROM Timesheet T1  
					LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON T1.DeveloperID = U.UserID
					LEFT JOIN (SELECT StaffID, LeaveProfileID FROM Staff) S ON U.StaffID =S.StaffID
					LEFT JOIN (SELECT * FROM LeaveProfileDetails) LPD ON S.LeaveProfileID = LPD.LeaveDefaultID
					WHERE ISNULL(T1.TimesheetID, 0) NOT IN (SELECT ISNULL(TimesheetID, 0)  FROM TimesheetBilling)
					AND T1.Timesheetdate BETWEEN @StartDate AND @EndDate
							
					UNION ALL
											
					--Timesheets already authorised
					SELECT TB.UserID, TB.ProjectID, TB.ModuleID, T.DevApptID,TB.Timesheetdate,
					isnull(TB.TotalHours,0) as [TSHours], isnull([BillingStatusID],0) as [BillingStatusID]
					FROM TimesheetBilling TB
					LEFT JOIN (SELECT TimesheetID, DevApptID FROM Timesheet) T ON TB.TimesheetID = T.TimesheetID
					LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON TB.UserID  = U.UserID
					LEFT JOIN (SELECT StaffID, LeaveProfileID FROM Staff) S ON U.StaffID =S.StaffID
					LEFT JOIN (SELECT * FROM LeaveProfileDetails) LPD ON S.LeaveProfileID = LPD.LeaveDefaultID
					WHERE 	TB.Timesheetdate BETWEEN @StartDate AND @EndDate
				) T
				LEFT JOIN Devappointment DA
					ON T.DevApptID = DA.DevApptID
				LEFT JOIN Projects P
					ON P.ProjectID = T.ProjectID
				LEFT JOIN Entity E
					ON E.EntityID = P.EntityID
				LEFT JOIN EntityContact EC
					ON EC.EntityContactID = P.EntityContactID
				LEFT JOIN (SELECT ModuleID, [Status], TimesheetReportCatID FROM Modules) M
					ON M.ModuleID = T.ModuleID
				LEFT JOIN Lookup MTRC
					ON M.TimesheetReportCatID = MTRC.LookupID
				LEFT JOIN Lookup LModStatus
					ON LModStatus.LookupID = M.[Status]
				LEFT JOIN Users 
					ON Users.UserID = T.UserID
				LEFT JOIN (SELECT StaffID, SupplierID, DepartmentID, JobDepartment,Firstname, Surname,StaffNum,ProvRate,CostToCompany FROM Staff) SS
					ON SS.StaffID = Users.StaffID
				LEFT JOIN ( SELECT  LookupID,  Class,  Value FROM Lookup WHERE Class LIKE 'DevApptStatus')LApptStat 
					ON LApptStat.LookupID = DA.DevApptStatus
				LEFT JOIN Lookup L
					ON L.LookupID = DA.TASKTYPEID
				LEFT JOIN Entity SE
					ON SS.SupplierID = SE.EntityID
				LEFT JOIN Lookup LS
					ON SS.Departmentid = LS.LookupID
				LEFT JOIN (SELECT  ModuleID,  MAX(FName) AS [Sub Task] FROM ClientActivityListItem GROUP BY ModuleID ) CALI
					ON T.ModuleID = CALI.ModuleID
				LEFT JOIN Lookup PT 
					ON PT.LookupID=P.projectTypeID
				LEFT JOIN Lookup JobDept
					ON JobDept.LookupID = SS.JobDepartment
				/*LEFT JOIN (SELECT  RCA.ModuleID,  RCA.ConsultantID,  RCA.ProjectID,  RCA.RateAmount FROM RateCardAmount RCA
						LEFT JOIN Projects P1 
							ON P1.ProjectID = RCA.ProjectID 
						WHERE ISNULL(RCA.IsCostToCompany, 0) = 0 AND GETDATE() BETWEEN P1.DateStart AND P1.DateEnd) MRR
					ON MRR.ModuleID = ISNULL(M.ModuleID, 0) AND MRR.ConsultantID = SS.StaffID  AND P.ProjectID = MRR.ProjectID
				LEFT JOIN (SELECT  RCA.ModuleID,  RCA.ConsultantID,  RCA.ProjectID,  RCA.RateAmount FROM RateCardAmount RCA
						LEFT JOIN Projects P1 
							ON P1.ProjectID = RCA.ProjectID
						WHERE ISNULL(RCA.IsCostToCompany, 0) = 1 AND GETDATE() BETWEEN P1.DateStart AND P1.DateEnd) MRC
				ON MRC.ModuleID = ISNULL(M.ModuleID, 0) AND MRC.ConsultantID = SS.StaffID AND P.ProjectID = MRC.ProjectID*/
				WHERE 1=1 
				
			) A
			GROUP BY A.UserID
	) DA
	ON DA.UserId = U.UserID


SET ANSI_WARNINGS ON
SET NOCOUNT OFF
--Select * From @Temp
--Final Report

SELECT StaffNum as [Staff No.], [Name], [Staff Type], [Division], [BusUnit] as [Business Unit], [Start Date], [Terminated Date], [Min. Hours], [Billable Hours], [Non-Billable Hours], [Time Off Hours], [Total Hours], [Variance]--,[Overtime Hours], [Overtime Daily Avg.], [Comments:] as [Comments]
FROM (
        SELECT 
			T.StaffNum,
			[T].[Name] AS [Name], 
			CASE WHEN T.isPermanent = 1 THEN 'Permanent' WHEN T.isContract = 1 THEN 'Contractor' WHEN T.IsOther = 1 THEN 'Other' END as [Staff Type],
			T.Division,
			T.[BusUnit],
			'' AS [Comments],
        CASE WHEN T.DateEmployed BETWEEN @StartDate AND @EndDate THEN convert(varchar,T.DateEmployed,111) END as [Start Date], 
        CASE WHEN T.EndDate BETWEEN @StartDate AND @EndDate THEN convert(varchar,T.EndDate,111) END as [Terminated Date], 
        CASE WHEN T.isContract = 1 THEN T.TSHrs  ELSE T.Hrs END as [Min. Hours],
        T.TSHrs as [Total Hours],
        T.TSHrs - CASE WHEN T.isContract = 1 THEN T.TSHrs ELSE T.Hrs END  as [Variance],
        T.TSBillableHrs as [Billable Hours],
        T.TSNonBillableHrs as [Non-Billable Hours],
        T.TSTimeOffHrs as [Time Off Hours],
		CASE WHEN T.TSHrs -  T.TSTimeOffHrs >  T.Hrs AND  T.isContract = 0 THEN
			T.TSHrs - T.Hrs  - T.TSTimeOffHrs 
		ELSE
			0
		END  as [Overtime Hours],
		CASE WHEN T.TSHrs -  T.TSTimeOffHrs >  T.Hrs AND  T.isContract = 0 THEN
			round((T.TSHrs - T.Hrs  - T.TSTimeOffHrs ) * (T.HrsPerDay / T.Hrs) ,2)
		ELSE
			0
        END as [Overtime Daily Avg.],
        '' as [Comments:],
        [T].[BusUnit] as [Rank1],
        1 as [Rank2]
        FROM @Temp T
        WHERE T.TSHrs is not null

        --UNION ALL 

        --SELECT Distinct
        --'<B>' + BusUnit, null, null, null, null, null,  null, null, null,null,null,null,null,
        --[BusUnit] as [Rank1],
        --0 as [Rank2]
        --FROM @Temp
        --WHERE TSHrs is not null
) A
ORDER BY Rank1, Rank2, [Name]
GO