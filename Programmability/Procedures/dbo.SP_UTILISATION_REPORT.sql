SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_UTILISATION_REPORT](@Startdate DateTime,@Enddate as DateTime)
AS
SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--DECLARE @StartDate as Datetime
--DECLARE @EndDate as Datetime
DECLARE @CurrentDate as Datetime

--SET @Startdate =  '2019/06/01'--'{startdate}'
--SET @Enddate = '2019/06/30' --'{enddate}'

--SET @Startdate =  DATEADD(MONTH,-1,GETDATE())
--SET @Enddate =  GETDATE()

DECLARE @Calendar TABLE
(
                Calday datetime,
                WorkDay int
)

SET @CurrentDate = @StartDate
WHILE @CurrentDate <= @EndDate
BEGIN
INSERT INTO @Calendar (CalDay)
	SELECT
		@CurrentDate
SET @CurrentDate = DATEADD(d, 1, @CurrentDate)
END

--Get the hours worked for each staff member during the date range
DECLARE @Temp TABLE
(
[StaffID] int,
[isContract] bit,
[Division] Varchar(200),
[Name] varchar(200),
[isActive] bit,
[DateEmployed] datetime,
[EndDate] datetime,
[HrsPerDay]  decimal(18,2),
[Hrs] decimal(18,2),
[TSHrs] decimal(18,2),
[TotHrs] decimal(18,2),
[ProjectName] Varchar(200),
[ReportCat] Varchar(200),
[ProjectNames] Varchar(200),
[ProjectID] int,
[ModuleID] int,
[BillingStatusID] INT,
[ModuleReportType] VARCHAR(200)
)


INSERT INTO @Temp

	SELECT
		SLP.StaffID,
	    SLP.isContract,
	    SLP.Division,
	    SLP.[Name],
	    SLP.isActive,
	    SLP.DateEmployed,
	    SLP.[EndDate],
	    SLP.[HrsPerDay],
	    SLP.[Hrs],
	    DA.[TSHours],
	    0,
	    DA.[ProjectName],
	    SLP.[Report Category],
	    DA.ProjectName,
	    DA.ProjectID,
	    DA.ModuleID,
		DA.BillingStatusID,
		DA.[ModuleReportType]
	FROM (SELECT
			S.StaffID
		   ,S.isContract
		   ,ISNULL(LBU.Value, 'Not Assigned') AS [Division]
		   ,ISNULL(S.Firstname, '') + ' ' + ISNULL(S.Surname, '') AS [Name]
		   ,S.isActive
		   ,S.DateEmployed
		   ,CASE
				WHEN ISNULL(S.isActive, 0) = 0 THEN S.TerminationDate
				ELSE NULL
			END AS [EndDate]
		   ,ISNULL(LPD.HoursPerDay, 8) AS [HrsPerDay]
		   ,SUM(ISNULL(LPD.HoursPerDay, 8)) AS [Hrs]
		   ,LR.Value AS [Report Category]
		FROM Staff S
		LEFT JOIN LeaveProfileDetails LPD
			ON S.LeaveProfileID = LPD.LeavedefaultID
		LEFT JOIN @Calendar C
			ON CHARINDEX(CONVERT(VARCHAR, DATEPART(dw, C.Calday)), ISNULL(LPD.WorkDays, '2,3,4,5,6')) > 0
		LEFT JOIN Lookup LBU
			ON S.Departmentid = LBU.LookupID
		LEFT JOIN Lookup LR
			ON LR.LookupID = S.ProjectReportCategoryID
			AND LR.class = 'GLReportCategory'
		WHERE C.Calday >= S.DateEmployed
		AND C.Calday <= (CASE
			WHEN ISNULL(S.isActive, 0) = 0 THEN S.TerminationDate
			ELSE @EndDate
		END)
		GROUP BY S.StaffID
				,S.isContract
				,LBU.Value
				,ISNULL(S.Firstname, '') + ' ' + ISNULL(S.Surname, '')
				,S.isActive
				,LR.Value
				,S.isContract
				,S.DateEmployed
				,CASE
					 WHEN ISNULL(S.isActive, 0) = 0 THEN S.TerminationDate
					 ELSE NULL
				 END
				,ISNULL(LPD.HoursPerDay, 8)) SLP
	LEFT JOIN Users U
		ON SLP.StaffID = U.StaffID
	LEFT JOIN (SELECT
			userID,
			SUM(ISNULL(TSHours, 0)) AS [TSHours],
			BillingStatusID,
			ModuleReportType,
			A.ProjectName,
			A.ProjectID,
			A.ModuleID
		FROM (SELECT
				T.UserID
			   ,[TSHours]
			   ,T.BillingStatusID
			   ,MTRC.value AS [ModuleReportType]
			   ,P.ProjectName
			   ,P.ProjectID
			   ,P.ModuleID
			FROM (
				--Timesheets not yet authorised
				SELECT
					T1.ProjectID
				   ,T1.DeveloperID AS [UserID]
				   ,T1.ModuleID
				   ,T1.DevApptID
				   ,T1.Timesheetdate
				   ,ISNULL(T1.HoursDone, 0) AS [TSHours]
				   ,ISNULL(T1.NeedInvoice, 0) AS [BillingStatusID]
				   ,NULL AS [LineID]
				   ,DA.Notes
				FROM Timesheet T1
				LEFT JOIN DevAppointment DA
					ON DA.DevApptID = T1.DevApptID
				WHERE T1.TimesheetID NOT IN (SELECT
						TimesheetID
					FROM TimesheetBilling)
				AND T1.Timesheetdate BETWEEN @StartDate AND @EndDate

				UNION ALL

				--Timesheets already authorised
				SELECT
					T.ProjectID
				   ,TB.UserID
				   ,TB.ModuleID
				   ,T.DevApptID
				   ,TB.Timesheetdate
				   ,ISNULL(TB.TotalHours, 0) AS [TSHours]
				   ,ISNULL(TB.[BillingStatusID], 0) AS [BillingStatusID]
				   ,CASE
						WHEN ISNULL(TB.DocType, 'Invoice') = 'Invoice' THEN TB.LineID
						ELSE NULL
					END AS [LineID]
				   ,TB.Notes
				FROM TimesheetBilling TB
				LEFT JOIN Timesheet T
					ON TB.TimesheetID = T.TimesheetID
				WHERE TB.Timesheetdate BETWEEN @StartDate AND @EndDate) T
			LEFT JOIN Devappointment DA
				ON T.DevApptID = DA.DevApptID
			LEFT JOIN Users U
				ON U.UserID = T.[UserID]
			LEFT JOIN Staff SS
				ON U.StaffID = SS.StaffID
			LEFT JOIN Entity SE
				ON SS.SupplierID = SE.EntityID
			LEFT JOIN Projects P
				ON P.ProjectID = T.ProjectID
			LEFT JOIN Entity E
				ON E.EntityID = P.EntityID
			LEFT JOIN Modules M
				ON M.ModuleID = T.ModuleID
			LEFT JOIN (SELECT
					SL.StaffID
				   ,SL.ChangedToDeptID
				   ,SL.EffectiveDate AS [FromDate]
				   ,ISNULL(MIN(SLi.EffectiveDate), '9999/12/31') AS [ToDate]
				FROM Staff_Log SL
				LEFT JOIN Staff_Log SLi
					ON SL.StaffID = SLi.StaffID
					AND Sli.EffectiveDate > SL.EffectiveDate
				GROUP BY SL.StaffID
						,SL.ChangedToDeptID
						,SL.EffectiveDate) SL
				ON SS.StaffID = SL.StaffID
				AND T.TimesheetDate BETWEEN SL.FromDate AND SL.ToDate

			LEFT JOIN DEBTOR_DETAIL DD
				ON T.LineID = DD.LineID
			LEFT JOIN DEBTOR_MASTER DM
				ON DD.DocID = DM.DocID
			LEFT JOIN (SELECT
					StaffID
				   ,ISNULL(FirstName, '') + ' ' + ISNULL(Surname, '') AS [Quality Controller ]
				FROM Staff) SQ
				ON P.ControllerID = SQ.StaffID
			LEFT JOIN Lookup LApptStat
				ON DA.DevApptStatus = LApptStat.LookupID
			LEFT JOIN Lookup LProjectDiv
				ON P.DivID = LProjectDiv.LookupID
			LEFT JOIN Lookup LProjectBusUnit
				ON P.JobDepartmentID = LProjectBusUnit.LookupID
			LEFT JOIN Lookup LProjectRepCat
				ON P.ProjectReportCategoryID = LProjectRepCat.LookupID
			LEFT JOIN Lookup PT
				ON P.ProjectTypeID = PT.LookupID
			LEFT JOIN Lookup LModStatus
				ON M.[Status] = LModStatus.LookupID
			LEFT JOIN Lookup LS
				ON SS.DepartmentID = LS.LookupID
			LEFT JOIN Lookup JobDept
				ON ISNULL(SL.ChangedToDeptID, SS.JobDepartment) = JobDept.LookupID
			LEFT JOIN Lookup SRepCat
				ON SS.ProjectReportCategoryID = SRepCat.LookupID
			LEFT JOIN Lookup LSJ
				ON SS.Position = LSJ.LookupID
			LEFT JOIN Lookup L
				ON L.LookupID = DA.TaskTypeID

			LEFT JOIN Lookup MTRC
				ON M.TimesheetReportCatID = MTRC.LookupID
			--{where}
			) A
		GROUP BY A.UserID,
					A.ProjectID,
					A.ProjectName,
					A.ModuleID,
					A.BillingStatusID,
					A.[ModuleReportType]) DA
		ON DA.UserId = U.UserID

UPDATE T SET [TotHrs] = TS.TSHrs
FROM @Temp T
LEFT JOIN 
	(SELECT StaffID , SUM(TSHrs) AS TSHrs FROM @Temp GROUP BY StaffID) TS
	ON TS.StaffID = T.StaffID



    
CREATE TABLE #UtilReport
(
	[Staff Name] VARCHAR(200),
    [Division] VARCHAR(200),
    [Report Category] VARCHAR(200),
    [Project Name] VARCHAR(200),
    [Hours Available] Decimal,
    [HRS] Decimal,
    [BillingType] VARCHAR(200),
	[Total Hours Recorded] Decimal,
    [Total Utilization %] Decimal,
    Rank1 VARCHAR(200),
    Rank2 INT,
    Rank3 VARCHAR(200),
    Rank4 VARCHAR(200)
)


INSERT INTO #UtilReport
SELECT
	[Name] AS [Staff Name]
   ,[Division]
   ,[ReportCat] AS [Report Category]
   ,[ProjectNames] AS [Project Name]
   ,CASE ISNULL([Planned Hours], 0.00)
		WHEN 0.00 THEN [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate) * A.HrsPerDay
		ELSE A.[Planned Hours]
	END AS [Hours Available]
   
	,TSHrs
	,A.BillStat
	
	,[Total Hours]
	,ROUND(([Total Hours] / (CASE ISNULL([Planned Hours], 0.00)
		WHEN 0.00 THEN [Min. Hours] -- [Time Off Hours]
		ELSE A.[Planned Hours]
	END)) * 100, 2) AS [Total Utilization %],
	A.Rank1,
	A.Rank2,
	A.Rank3,
	A.Rank4
FROM (SELECT
		(CASE
			WHEN (T.TSHrs -
						   CASE
							   WHEN T.isContract = 1 THEN T.TSHrs
							   ELSE T.Hrs
						   END) < 0 THEN '<RED>'
			WHEN (((T.TSHrs - T.Hrs) * T.HrsPerDay) / T.Hrs) >= 2 THEN '<BLUE>'
			ELSE ''
		END) + [T].[Name] AS [Name]
	   ,CASE
			WHEN T.DateEmployed BETWEEN @StartDate AND @EndDate THEN CONVERT(VARCHAR, T.DateEmployed, 111)
		END AS [Start Date]
	   ,CASE
			WHEN T.EndDate BETWEEN @StartDate AND @EndDate THEN CONVERT(VARCHAR, T.EndDate, 111)
		END AS [Terminated Date]
	   ,CASE
			WHEN T.isContract = 1 THEN T.TotHrs
			ELSE T.Hrs
		END AS [Min. Hours]
		--Dylan 20180822 not sure what this calculationw as trying to do, removed it as it was fucking with the hours available
	 --  ,(((SELECT
		--		SUM(ISNULL(Value, 0.00))
		--	FROM ProjectPlanning
		--	WHERE projectID = T.ProjectID
		--	AND staffID = T.StaffID
		--	AND WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))
		--/ ([dbo].[GetActualWorkingDaysInDateRange](DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate), DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))))
		--* [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate)) AS [Planned Hours]
		,PP.PHours AS [Planned Hours]
		
	   ,T.TSHrs
	   ,T.TotHrs AS [Total Hours]

	   ,[T].[Division] AS [Division]
	   ,ISNULL([T].[ReportCat],'') AS [ReportCat]
	   ,T.[ProjectNames]
	   ,T.HrsPerDay
	   
	   ,CASE WHEN [ModuleReportType] LIKE '%leave% 'THEN 'Time Off' ELSE LBillingStatus.Value END AS BillStat
		   
	   ,[T].[Division] AS [Rank1]
	   ,1 AS [Rank2]
	   ,Name as [Rank3]
	   ,[ReportCat] as [Rank4]
	FROM @Temp T
	LEFT JOIN 
		(SELECT
			SUM(ISNULL(Value, 0.00)) AS PHours,
			ProjectID,
			StaffID
		FROM ProjectPlanning
		WHERE WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate)))
		GROUP BY ProjectID,StaffID,WeekStart) PP
			On PP.projectID = T.ProjectID
				AND PP.staffID = T.StaffID
				
	LEFT JOIN (SELECT LookupID,Value FROM Lookup
						WHERE Class LIKE 'Billing Status'
						UNION ALL SELECT 0,'Billable'
						UNION ALL SELECT 1,'Non-Billable'
						UNION ALL SELECT 2,'In Progress'
						UNION ALL SELECT 3,'Overtime'
						UNION ALL SELECT 4,'Non-Billable, No Cost'
						) LBillingStatus
				ON T.BillingStatusID = LBillingStatus.LookupID
				
	WHERE T.TSHrs IS NOT NULL

	UNION ALL

	SELECT
		B.Name
	   ,NULL
	   ,NULL
	   ,SUM(B.[Min. Hours]) AS [Min. Hours]
	   ,SUM(B.[Planned Hours]) AS [Planned Hours]
	   ,NULL
	   ,SUM(B.[Total Hours]) AS [Total Hours]
	   ,NULL
	   ,NULL
	   ,NULL	  
	   ,SUM(B.HrsPerDay) AS [HrsPerDay]
	   
	   ,NULL
	   
	   ,[Rank1]
	   ,[Rank2]
	   ,'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz' as [Rank3]
	   ,'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz' as [Rank4]
	FROM (SELECT
			'<B> Sub Total: Divison: ' + T.Division AS [Name]
		   ,CASE
				WHEN T.isContract = 1 THEN ISNULL(T.TSHrs, 0)
				ELSE ISNULL(T.Hrs, 0)
			END AS [Min. Hours]
		   ,(((SELECT
					SUM(ISNULL(Value, 0.00))
				FROM ProjectPlanning
				WHERE projectID = T.ProjectID
				AND staffID = T.StaffID
				AND WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))
			/ ([dbo].[GetActualWorkingDaysInDateRange](DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate), DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))))
			* [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate)) AS [Planned Hours]
		   ,T.TSHrs AS [Total Hours]
		   ,[T].[Division] AS [Rank1]
		   ,3 AS [Rank2]
		   ,T.HrsPerDay
		FROM @Temp T
		WHERE TSHrs IS NOT NULL) B
	GROUP BY B.Name
			,[Rank1]
			,[Rank2]
			
			
			
			
--*************************************************************************************************************************************************
	UNION ALL
	SELECT
		'<B>' + ' Sub Total: ' + B.Name
	   ,NULL
	   ,NULL
	   ,SUM(B.[Min. Hours]) AS [Min. Hours]
	   ,SUM(B.[Planned Hours]) AS [Planned Hours]
	   ,NULL
	   ,SUM(B.[Total Hours]) AS [Total Hours]
	   ,NULL
	   ,NULL
	   ,NULL
	   ,SUM(B.HrsPerDay) AS [HrsPerDay]
	   
	   ,NULL
	   
	   ,[Rank1]
	   ,[Rank2]
	   ,Name as [Rank3]
	   ,Reportcat AS [Rank4]
	FROM (SELECT
			T.Name AS [Name]
		   ,CASE
				WHEN T.isContract = 1 THEN ISNULL(T.TSHrs, 0)
				ELSE ISNULL(T.Hrs, 0)
			END AS [Min. Hours]
		   ,(((SELECT
					SUM(ISNULL(Value, 0.00))
				FROM ProjectPlanning
				WHERE projectID = T.ProjectID
				AND staffID = T.StaffID
				AND WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))
			/ ([dbo].[GetActualWorkingDaysInDateRange](DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate), DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))))
			* [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate)) AS [Planned Hours]
		   ,T.TSHrs AS [Total Hours]
		   ,[T].[Division] AS [Rank1]
		   ,2 AS [Rank2]
		   ,T.HrsPerDay
		   ,ISNULL(T.ReportCat,'') AS ReportCat
		FROM @Temp T
		WHERE TSHrs IS NOT NULL) B
	GROUP BY B.Name
			,B.ReportCat
			,[Rank1]
			,[Rank2]
			
			
			
--*************************************************************************************************************************************************
	UNION ALL
	SELECT
		'<B>' + ' Sub Total: Report Category ' + ReportCat
	   ,NULL
	   ,NULL
	   ,SUM(B.[Min. Hours]) AS [Min. Hours]
	   ,SUM(B.[Planned Hours]) AS [Planned Hours]
	   ,NULL
	   ,SUM(B.[Total Hours]) AS [Total Hours]
	   ,NULL
	   ,NULL
	   ,NULL
	   ,SUM(B.HrsPerDay) AS [HrsPerDay]
	   
	   ,NULL
	   
	   ,[Rank1]
	   ,[Rank2]
	   ,Name as [Rank3]
	   ,ReportCat AS [Rank4]
	FROM (SELECT
			T.Name AS [Name]
		   ,CASE
				WHEN T.isContract = 1 THEN ISNULL(T.TSHrs, 0)
				ELSE ISNULL(T.Hrs, 0)
			END AS [Min. Hours]
		   ,(((SELECT
					SUM(ISNULL(Value, 0.00))
				FROM ProjectPlanning
				WHERE projectID = T.ProjectID
				AND staffID = T.StaffID
				AND WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))
			/ ([dbo].[GetActualWorkingDaysInDateRange](DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate), DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))))
			* [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate)) AS [Planned Hours]
		   ,T.TSHrs AS [Total Hours]
		   ,[T].[Division] AS [Rank1]
		   ,2 AS [Rank2]
		   ,T.HrsPerDay
		   ,ISNULL(T.ReportCat,'') AS ReportCat
		FROM @Temp T
		WHERE TSHrs IS NOT NULL
			AND ISNULL(ReportCat,'') <> ''
		) B
	GROUP BY B.Name
			,ReportCat
			,[Rank1]
			,[Rank2]
			
			
			
--*************************************************************************************************************************************************
	UNION ALL
	SELECT
		'<B>' + ' Grand Total: '
	   ,NULL
	   ,NULL
	   ,SUM(B.[Min. Hours]) AS [Min. Hours]
	   ,SUM(B.[Planned Hours]) AS [Planned Hours]
	   ,NULL
	   ,SUM(B.[Total Hours]) AS [Total Hours]
	   ,NULL
	   ,NULL
	   ,NULL
	   ,SUM(B.HrsPerDay) AS [HrsPerDay]
	   
	   ,NULL
	   	   
	   ,'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz'
	   ,'999999999'
	   ,'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz' as [Rank3]
	   ,'zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz' as [Rank4]
	FROM (SELECT
			T.Name AS [Name]
		   ,CASE
				WHEN T.isContract = 1 THEN ISNULL(T.TSHrs, 0)
				ELSE ISNULL(T.Hrs, 0)
			END AS [Min. Hours]
		   ,(((SELECT
					SUM(ISNULL(Value, 0.00))
				FROM ProjectPlanning
				WHERE projectID = T.ProjectID
				AND staffID = T.StaffID
				AND WeekStart BETWEEN DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate) AND DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))
			/ ([dbo].[GetActualWorkingDaysInDateRange](DATEADD(DAY, -1 * DATEPART(dw, @StartDate) + 1, @StartDate), DATEADD(DAY, 7, (@EndDate - DATEPART(dw, @EndDate))))))
			* [dbo].[GetActualWorkingDaysInDateRange](@StartDate, @EndDate)) AS [Planned Hours]
		   ,T.TSHrs AS [Total Hours]
		   ,[T].[Division] AS [Rank1]
		   ,2 AS [Rank2]
		   ,T.HrsPerDay
		   ,ISNULL(T.ReportCat,'') AS ReportCat
		FROM @Temp T
		WHERE TSHrs IS NOT NULL
		) B
			
			) A





DECLARE @query		NVARCHAR(MAX)
DECLARE @cols		NVARCHAR(MAX)
DECLARE @selcols	NVARCHAR(MAX)
DECLARE @totcols	NVARCHAR(MAX)


SELECT @selcols = COALESCE (@selcols + ',' + Name + ' AS [' +Colname + ']', 
										'' + Name + ' AS [' + Colname + ']')
               FROM 
               (SELECT DISTINCT 
					'SUM([' + [BillingType] + '])' As Name,
					[BillingType] + 'Hours' As Colname,
					1 as Rank
                FROM #UtilReport T
				WHERE [BillingType] IS NOT NULL
				
				UNION ALL
				
				SELECT DISTINCT 
					--'SUM([' + [BillingType] + '])' As Name,
					'ROUND((SUM([' + [BillingType] + ']) / [Hours Available]) * 100, 2)' As Name,
					[BillingType] + 'UtilizationPerc' As Colname,
					2 as Rank
                FROM #UtilReport T
				WHERE [BillingType] IS NOT NULL

				) PV 
				Order BY Colname,Rank

               


SELECT @cols = COALESCE (@cols + ',[' + Colname + ']', 
								  '[' + Colname + ']')
               FROM    
                (SELECT DISTINCT 
					[BillingType] As Colname,
					1 as Rank
                FROM #UtilReport T
				WHERE [BillingType] IS NOT NULL
				
				) PV 
               ORDER BY Rank


SET @query = 
'
SELECT  
	[Staff Name] StaffName,
    [Division] ,
    [Report Category] ReportCategory,
    [Project Name] ProjectName,
    [Hours Available] HoursAvailable,
    ' + @selcols + ',
	[Total Hours Recorded] TotalHoursRecorded,
    [Total Utilization %] TotalUtilisationPerc 	
	
FROM #UtilReport X
PIVOT 
(
	SUM([HRS])
	FOR [BillingType] IN (' + @cols + ')
)P

  GROUP BY 
  [Staff Name],      
  [Division] ,      
  [Report Category] ,      
  [Project Name],      
  [Hours Available] , 
  [Total Hours Recorded] ,      
  [Total Utilization %] ,
  Rank1,
  Rank3, 
  Rank2

ORDER BY Rank1,Rank3, Rank2, [Staff Name]
'

EXEC sp_Executesql @query




SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO