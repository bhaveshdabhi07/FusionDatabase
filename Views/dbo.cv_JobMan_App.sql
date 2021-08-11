SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[cv_JobMan_App]
AS

select distinct 
    projects.projectid
    ,isnull(ProjectNum,projects.projectid) as [Job No.]
    --,left('00000000', 8- len(CASE WHEN projects.FromDoc = 'Quote' then FromDocID else [Sales Order Number] end)) + convert(varchar,CASE WHEN projects.FromDoc = 'Quote' then FromDocID else [Sales Order Number] end) as [Sales Order Number]
    ,e.company as "Holding Company"
    ,ea.company as "Company"
    ,projects.projectname as "Job Name"
    ,/*p.projectstate*/ ls.value as [State]
    ,l.value as [Job Type]
    --,convert(varchar,PDS.[Start Date], 111) as [Start Date]
    --,convert(varchar,PDE.[End Date],111) as [End Date]
    --,convert(varchar,projects.dateadded,111) as "Date Created"
    --,CONVERT(VARCHAR,projects.ReleaseDate, 111) as [Date Released]
    --,CONVERT(VARCHAR,projects.DateManufactured, 111) as [Date Manufactured]
    --,CONVERT(VARCHAR,projects.CustomerDueDate, 111) as [Due Date]
    --,isnull( [NoAppts], 0 ) as [No. of Appointments]
    --,ClientPO as [Client Order Number]
    ,CASE ISNULL(isComplete,0) WHEN 0 Then 'Open' ELSE 
'Complete' END as [Status],
        dbo.jobentitylist(projects.projectID) AS [Contact],
        dbo.jobtechlist(projects.projectID) AS [Technician]
--CONVERT(VARCHAR,JP.[Date Modified],111) as [Date Modified],
--JP.[Modifeieb by] as [Modified by],
--DDM2.DocID AS [Invoice]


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
LEFT JOIN (SELECT DocID, DocNo as [Sales Order Number] FROM Debtor_Master WHERE DocType in ('Sales Order','Quote')) DM ON DM.DocID = projects.FromDocID
Left Join (Select Top 1 PM.[DateModified] as [Date Modified],isnull(US.FirstName,'') + ' ' + isnull(Surname,'') as [Modifeieb by],PM.[ProjectID] as PID From ProjectModified PM Left Join USers US on US.UserID =PM.ModifiedBy Order by PM.[DateModified] desc ) JP on JP.PID= Projects.ProjectID
LEFT JOIN (SELECT MIN(DocID) AS [DocID], ProjectID FROM DEBTOR_MASTER WHERE DocType = 'Invoice' GROUP BY ProjectID) DDM ON Projects.ProjectID = DDM.ProjectID
LEFT JOIN (SELECT DocID, DocNo FROM DEBTOR_MASTER) DDM2 ON DDM2.DocID = DDM.DocID


--{where}
--order by projects.projectname
GO