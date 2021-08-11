SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Timesheet_by_Rate_Average] (@StartDate datetime, @EndDate datetime, @ProjectId int)
AS

------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2021/05/31

------------------------------------------------
--Test Params
--DECLARE @StartDate datetime = '2021-05-01'
--DECLARE @EndDate datetime = '2021-05-31'
--DECLARE @ProjectId int = 24

DECLARE @TotalTime as float = (Select SUM(Hoursdone) as [TotalTime] From Timesheet T Where CAST(TimesheetDate as date) >= CAST(@StartDate as date)
AND CAST(TimesheetDate as date) <= CAST(@EndDate as date))

--Time Spent By
Select 
	S.FirstName + ' ' + S.Surname as TimeSpentBy,
	SUM(T.HoursDone) as [Hours],
	Cast(AVG(RA.RateAmount) as decimal(18,2)) as Rate,
	Cast(SUM(T.HoursDone) * AVG(RA.RateAmount) as decimal(18,2))  as TotalHours
From Timesheet T
Left Join Users U
ON T.DeveloperID = U.USerID
LEft Join Staff S
ON U.StaffID = S.StaffID
Left Join (Select * From RateCardAmount Where CAST(@StartDate as date) >= CAST(ValidFrom as date) AND CAST(@StartDate as date) <= CAST(ValidTo as date) AND ISNULL(IsCostToCompany,0) = 0) RA
ON T.ProjectID = RA.ProjectID AND T.ModuleID = RA.ModuleID AND S.StaffID = RA.ConsultantID
Where CAST(T.TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(T.TimesheetDate as date) <= CAST(@EndDate as date)
AND (@ProjectID IS NULL OR T.ProjectID = @ProjectID)
AND (@ProjectID IS NULL OR RA.ProjectID = @ProjectId)
Group By S.Firstname,S.Surname

--Time Spent On
Select 
	M.ModuleName TimeSpentOn,
	SUM(T.HoursDone) as [Hours],
	ROUND(((SUM(HoursDone) / @TotalTime) * 100),2) as PercOfTotal,
	Cast(ROUND(SUM(T.HoursDone) * AVG(RA.RateAmount),2) as decimal(18,2)) as TotalHours
From Timesheet T
Left Join Modules M
ON T.ModuleID = M.ModuleID
Left Join Users U
ON T.DeveloperID = U.USerID
LEft Join Staff S
ON U.StaffID = S.StaffID
Left Join (Select * From RateCardAmount Where  CAST(@StartDate as date) >= CAST(ValidFrom as date) AND CAST(@StartDate as date) <= CAST(ValidTo as date) AND ISNULL(IsCostToCompany,0) = 0) RA
ON T.ProjectID = RA.ProjectID AND T.ModuleID = RA.ModuleID AND S.StaffID = RA.ConsultantID
Where CAST(T.TimesheetDate as date) >= CAST(@StartDate as date) AND CAST(T.TimesheetDate as date) <= CAST(@EndDate as date)
AND (@ProjectID IS NULL OR T.ProjectID = @ProjectID)
AND (@ProjectID IS NULL OR RA.ProjectID = @ProjectId)
Group By M.ModuleName
GO