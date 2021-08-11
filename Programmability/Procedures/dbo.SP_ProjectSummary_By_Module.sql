SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_ProjectSummary_By_Module] (@ProjectID int,@DateFrom datetime,@DateTo datetime)
AS

--Created By	:	Freddy Schlechter
--Created Date	:	2020/06/23

--DECLARE @ProjectID int = 293
--DECLARE @DateFrom datetime = '2020/01/01 00:00:00.000'
--DECLARE @DateTo datetime = '2020/06/23 23:59:59.999'

SELECT
ISNULL([ModuleName],'') As [TIMESPENTON],
null,
CAST(SUM([HoursCaptured]) AS decimal) AS [HRS],
null
FROM (
	select 
	P.ProjectID,
	LPos.Value as position,
	SUM(hoursdone) as HoursCaptured,
	modules.ModuleName as ModuleName
	from timesheet t
	left join projects p on p.projectid = t.projectid
	LEFT JOIN Lookup LD ON LD.LookupID = P.DivID 
	LEFT JOIN (SELECT Firstname+ ' '+Surname AS [ProjectManager] , StaffID FROM Staff) PM
	ON P.ProjectManagerID = PM.StaffID
	LEFT JOIN (SELECT ProjectID, min(endDate) as [EndDate] FROM Modules where isnull(Progress,0) < 100  Group by ProjectID) PDEDR
	ON P.ProjectID = PDEDR.ProjectID
	LEFT JOIN projectstate PS ON P.ProjectStateID = PS.ProjectStateID
	left join entity e on e.entityid = p.entityid
	left join entitycontact ec on ec.entitycontactid = p.entitycontactid
	left join modules on modules.moduleid = t.moduleid
	LEFT JOIN (SELECT ModuleID, SUM(EstHours) as EstHours FROM Modules GROUP BY ModuleID) M ON M.ModuleID = t.ModuleID
	LEFT JOIN (SELECT ProjectID, ModuleID, SUM(EstHours) as EstHours FROM ClientActivityList
	GROUP BY ProjectID, ModuleID) CAL ON CAL.ProjectID = P.ProjectID AND CAL.ModuleID = modules.ModuleID
	left join users on users.userid = t.developerid
	left join Staff S on S.StaffID = users.StaffID
	left join Devappointment dappt on dappt.DevApptID = t.DevApptID
	left join lookup l on l.lookupid = dappt.TASKTYPEID
	left join Lookup LPos on LPos.LookupID = S.position
	Left Join ratecardamount R on R.ModuleID=M.ModuleID and S.StaffID=R.ConsultantID
	LEFT JOIN ProjectSLA SLA ON SLA.ProjectID = P.ProjectID AND Month(t.Timesheetdate) -1 = SLA.MonthInt AND Year(t.Timesheetdate) = YEAR(SLA.StartDate)
	WHERE  (P.ProjectID in (@ProjectID) ) AND CONVERT(VARCHAR,T.TimesheetDate,111) BETWEEN @DateFrom AND @DateTo
	GROUP BY P.ProjectID, LPos.Value, modules.ModuleName
) A
--WHERE [ProjectID] = 21
GROUP BY ModuleName
GO