SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--cv_JobMan
CREATE VIEW [dbo].[V_RPT_JobCheckList]
AS
select distinct 
    projects.projectid
    ,isnull(ProjectNum,projects.projectid) as [Job No.]
    ,e.company as "Holding Company"
    ,ea.company as "Company"
    ,projects.projectname as "Job Name"
    ,/*p.projectstate*/ ls.value as [State]
    ,l.value as [Job Type]
    ,convert(varchar,PDS.[Start Date], 111) as [Start Date]
    ,convert(varchar,PDE.[End Date],111) as [End Date]
    ,convert(varchar,projects.dateadded,111) as "Date Added"
    ,isnull( [NoAppts], 0 ) as [No. of Appointments]
    ,ClientPO as [Client Order Number]
    ,CASE ISNULL(isComplete,0) WHEN 0 Then 'Open' ELSE 'Complete' END as [Status]
    ,JCL.Questions
    ,CASE WHEN ISNULL(JCL.isUncertain, 0) = 1 then 'Uncertain' ELSE 
		CASE WHEN ISNULL(JCL.IsYes, 0) = 1 THEN 'Yes' ELSE 'No' END
	END as [Answer]
from projects
left join entitycontact on entitycontact.entitycontactid = projects.entitycontactid
left join projectstate p on p.projectstateid = projects.projectstateid
left join entity e on e.entityid = projects.entityid
LEFT JOIN Entity EA ON EA.EntityID = Projects.AddEntityID
left join modules m on m.projectid = projects.projectid
left join timesheet t on t.moduleid = m.moduleid
Left join lookup l on l.lookupid = projects.ProjectTypeID
left join (SELECT ProjectID, Min(ProjDate) as [Start Date] FROM ProjectDates group by ProjectID) PDS
ON Projects.ProjectID  = PDS.ProjectID
left join (SELECT ProjectID, Max(ProjDate) as [End Date] FROM ProjectDates group by ProjectID) PDE
ON Projects.ProjectID  = PDE.ProjectID
Left Join lookup ls on ls.lookupid = projects.ProjectStateID
LEFT JOIN (SELECT Count(AppointmentID) as [NoAppts],ProjectID FROM Appointment where ProjectID is not null Group by ProjectID) A 
ON Projects.ProjectID = A.ProjectID
left join job_stock js on js.ProjectID = Projects.ProjectID
left join jobtechnician jt on jt.ProjectID = Projects.ProjectID
LEFT JOIN JobCheckList JCL ON JCL.JobID = projects.ProjectID
WHERE ISNULL(projects.IsJob,0) = 1
AND JCL.JobChecklistID IS NOT NULL
GO