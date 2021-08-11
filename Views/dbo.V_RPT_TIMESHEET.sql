SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE VIEW [dbo].[V_RPT_TIMESHEET]
AS
SELECT
[timesheetid],
[Company],
[Project No.],
[Project Name],
[Module Name],
[Timeheet Date],
[Estimated Hours],
[Developer],
[Department],
[Staff Division],
[Hours Captured],
[Hours Rounded],
[Dev Rate(%)],
[Actual Hours],
[Notes],
[Not Quoted For],
[Billable],
[Approved],
[Task Type],
[Year],
[Month Num],
[Month],
[SLA Hours],
[Adjusted Hours],
[SLA Hours] - 
[Adjusted Hours] as [UnderOver],
[Count],
[Project State],
[Days Remaining],
[ProjectManager],
[Division],
 RateAmount
 , [Amount]
FROM (
select 
	t.timesheetid,
	e.company as "Company",
	P.ProjectID as [Project No.],
	p.projectname as "Project Name", 
	modules.modulename as "Module Name",
	convert(varchar,timesheetdate,111) as "Timeheet Date",
	M.EstHours as [Estimated Hours],
	users.username as "Developer",
	LDep.Value AS "Department",
	LDiv.Value AS "Staff Division",
	hoursdone as "Hours Captured",
	case when hoursdone < 1 then 1 else Round(hoursdone,0)end as "Hours Rounded",
	Convert(varchar,Cast(isnull(s.StaffRatePerc,0) as Money),1) as [Dev Rate(%)],
	(isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0) as [Actual Hours],
	projectstatus as "Notes",
	'Not Quoted For' = case(isnull(t.OutOfSpec,0)) when 0 then 'No' else 'Yes' end,
	'Billable' = case(isnull(t.NeedInvoice,0)) when 0 then 'No' else 'Yes' end,
	t.Approved,
	l.Value As 'Task Type',
	YEAR(timesheetdate) as [Year],
	MONTH(TimesheetDate) as [Month Num],
	DATENAME(MONTH, Timesheetdate) as [Month],
	--SLA.Hours as [SLA Hours],
	--[AdjustedHours] as [Adjusted Hours],
	0 as [SLA Hours],
	0 as [Adjusted Hours],
	1 as [Count],
	PS.ProjectState AS [Project State],
	isnull(datediff(d,getdate(),  PDEDR.EndDate),0)  as [Days Remaining],
	[ProjectManager] as [ProjectManager],
	LD.Value as [Division]
	  ,RateAmount
  ,RateAmount*(ISNULL(S.StaffRatePerc,0)/100)*ISNULL(HoursDone,0)  as [Amount]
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
Left Join (SELECT * FROM ratecardamount where ISNULL(IsCostToCompany,0) =0) R on R.ModuleID=M.ModuleID and S.StaffID=R.ConsultantID
LEFT JOIN ProjectSLA SLA ON SLA.ProjectID = P.ProjectID AND Month(t.Timesheetdate) -1 = SLA.MonthInt AND Year(t.Timesheetdate) = YEAR(SLA.StartDate)
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup WHERE Class LIKE 'jobdepartment')LDep ON LDep.LookupID = S.JobDepartment
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup WHERE Class LIKE 'divisions')LDiv ON Ldiv.LookupID = S.DepartmentID
LEFT JOIN 
(SELECT 
ProjectID,
Year([Date]) as [TSYear], 
Month([Date]) as [TSMonth] , 
AVG(isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00)) as [AvgOutput], 
sum((isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00) /100) * (cast(datediff(n, [Date], EndDate) as float) /60)) as [AdjustedHours]  
FROM DevAppointment DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U 
ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, StaffRatePerc FROM Staff) S
ON U.StaffID = S.StaffID
Group By ProjectID,Year([Date]) , Month([Date])
) AO
ON SLA.ProjectID = AO.ProjectID  AND year(DateAdd(MM,SLA.MonthInt,SLA.StartDate)) = AO.TSYear AND  Month(DateAdd(MM,SLA.MonthInt,SLA.StartDate)) = AO.TSMonth

--WHERE P.ProjectID = 408
--AND timesheetdate between '2012-01-01' AND '2012-07-01'


UNION ALL

select 
	null,--t.timesheetid,
	e.company as "Company",
	null,--P.ProjectID as [Project No.],
	p.projectname as "Project Name", 
	null,--modules.modulename as "Module Name",
	null,--convert(varchar,timesheetdate,111) as "Timeheet Date",
	null,--M.EstHours as [Estimated Hours],
	null,--users.username as "Developer",
	null, --JobDepartment
	null, --Dev Division
	null,--hoursdone as "Hours Captured",
	null,--case when hoursdone < 1 then 1 else Round(hoursdone,0)end as "Hours Rounded",
	null,--Convert(varchar,Cast(isnull(s.StaffRatePerc,0) as Money),1) as [Dev Rate(%)],
	null,--(isnull(s.StaffRatePerc,0)/100)*isnull(hoursdone,0) as [Actual Hours],
	null,--projectstatus as "Notes",
	null,--'Not Quoted For' = case(isnull(t.OutOfSpec,0)) when 0 then 'No' else 'Yes' end,
	null,--'Billable' = case(isnull(t.NeedInvoice,0)) when 0 then 'No' else 'Yes' end,
	null,--t.Approved,
	null,--l.Value As 'Task Type',
	year(DateAdd(MM,SLA.MonthInt,SLA.StartDate)) as [Year],
	null,--MONTH(TimesheetDate) as [Month Num],
	DATENAME(MONTH, DateAdd(MM,SLA.MonthInt,SLA.StartDate)) as [Month],
	SLA.Hours as [SLA Hours],
	[AdjustedHours] as [Adjusted Hours],
	1 as [Count],
	PS.ProjectState AS [Project State],
	isnull(datediff(d,getdate(),  PDEDR.EndDate),0)  as [Days Remaining],
	[ProjectManager] as [ProjectManager],
	LD.Value as [Division],
	  null as RateAmount
  ,null  as [Amount]
from projects p
LEFT JOIN Lookup LD ON LD.LookupID = P.DivID 
LEFT JOIN (SELECT ProjectID, min(endDate) as [EndDate] FROM Modules where isnull(Progress,0) < 100  Group by ProjectID) PDEDR
         ON P.ProjectID = PDEDR.ProjectID
left join entity e on e.entityid = p.entityid
left join entitycontact ec on ec.entitycontactid = p.entitycontactid
LEFT JOIN ProjectSLA SLA ON SLA.ProjectID = P.ProjectID --AND Month(t.Timesheetdate) -1 = SLA.MonthInt AND Year(t.Timesheetdate) = YEAR(SLA.StartDate)
LEFT JOIN projectstate PS ON P.ProjectStateID = PS.ProjectStateID
LEFT JOIN (SELECT Firstname+ ' '+Surname AS [ProjectManager] , StaffID FROM Staff) PM
ON P.ProjectManagerID = PM.StaffID
LEFT JOIN 
(SELECT 
ProjectID,
Year([Date]) as [TSYear], 
Month([Date]) as [TSMonth] , 
AVG(isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00)) as [AvgOutput], 
sum((isnull(isnull(DA.StaffCurrentRate,S.StaffRatePerc),100.00) /100) * (cast(datediff(n, [Date], EndDate) as float) /60)) as [AdjustedHours]  
FROM DevAppointment DA
LEFT JOIN (SELECT UserID, StaffID FROM Users) U 
ON DA.ForUserID = U.UserID
LEFT JOIN (SELECT StaffID, StaffRatePerc FROM Staff) S
ON U.StaffID = S.StaffID

Group By ProjectID,Year([Date]) , Month([Date])
) AO
ON SLA.ProjectID = AO.ProjectID  AND year(DateAdd(MM,SLA.MonthInt,SLA.StartDate)) = AO.TSYear AND  Month(DateAdd(MM,SLA.MonthInt,SLA.StartDate)) = AO.TSMonth

--WHERE P.ProjectID = 408
--AND YEAR(SLA.StartDate) = 2012

) Z


--ORDER BY timesheetdate

--SELECT * FROM ClientActivities
--SELECT * FROM ClientActivityList







GO