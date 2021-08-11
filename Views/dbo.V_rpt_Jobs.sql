SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_rpt_Jobs] as

select distinct 
    projects.projectid
    ,isnull(ProjectNum,projects.projectid) as [Job No.]
    ,[Sales Order Number]
    ,e.company as "Holding Company"
    ,ea.company as "Company"
    ,projects.projectname as "Job Name"
    ,/*p.projectstate*/ ls.value as [State]
    ,l.value as [Job Type]
    --,convert(varchar,PDS.[Start Date], 111) as [Start Date]
    --,convert(varchar,PDE.[End Date],111) as [End Date]
    ,convert(varchar,projects.dateadded,111) as "Date Created"
    ,DATENAME(MONTH, projects.dateadded)as "Month Created"
	,DATENAME(yyyy, projects.dateadded) as "Year Created"
    ,CONVERT(VARCHAR,projects.ReleaseDate, 111) as [Date Released]
     ,DATENAME(MONTH, projects.ReleaseDate)as "Month Released"
	,DATENAME(yyyy, projects.ReleaseDate) as "Year Released"
    ,CONVERT(VARCHAR,projects.DateManufactured, 111) as [Date Manufactured]
    ,DATENAME(MONTH, projects.DateManufactured)as "Month Manufactured"
	,DATENAME(yyyy, projects.DateManufactured) as "Year Manufactured"
    ,CONVERT(VARCHAR,projects.CustomerDueDate, 111) as [Due Date]
    ,DATENAME(MONTH, projects.CustomerDueDate)as "Month Due"
	,DATENAME(yyyy, projects.CustomerDueDate) as "Year Due"
    ,isnull( [NoAppts], 0 ) as [No. of Appointments]
    ,ClientPO as [Client Order Number]
    ,CASE ISNULL(isComplete,0) WHEN 0 Then 'Open' ELSE 
'Complete' END as [Status]
,1 as [Count]
,isnull(projects.ManufacturingTime,0) as [Job Time(hrs)]
,isnull(projects.ProjectNotes,'') as [Job Details]
,isnull(projects.CompletionNotes,'') as [Job Completion Notes]
 ,convert(varchar,AT.[Date],111) as "Appointment Start Date"
 ,convert(varchar,AT.[Date],108) as "Appointment Start Time"
  ,convert(varchar,AT.EndDate,111) as "Appointment End Date"
   ,convert(varchar,AT.EndDate,108) as "Appointment End Time"
   ,Isnull(S.FirstName,'') + ' ' + Isnull(S.Surname ,'') as [Job Manager]
    ,Isnull(SJ.FirstName,'') + ' ' + Isnull(SJ.Surname ,'') as [Technician]
    ,Isnull(LMJ.Value,'') as [Machine]
     ,Isnull(ECH.FirstName,'') + ' ' + Isnull(ECH.Surname ,'') as [Holding Contact]
      ,Isnull(ECC.FirstName,'') + ' ' + Isnull(ECC.Surname ,'') as [Contact]
       , (SELECT TOP 1 NOTE FROM 

        (
        SELECT Y.EntityID,ISNULL(CallSubject + ' ' ,'')+ ISNULL(CallDescription,'') AS NOTE,CallDate AS [DATEADDED] FROM CallLog CC
        Left Join Entitycontact Y on Y.EntitycontactID=CC.EntitycontactID
        
        UNION ALL
        
        SELECT EntityID,ISNULL([Subject]  ,'') + ' '+ ISNULL([Notes],'') AS NOTE,[Date] AS [DATEADDED]  FROM Appointment  
        
        UNION ALL

        SELECT EntityID,[Description],Date AS [DATEADDED] FROM Notes 

        ) X  WHERE X.EntityID = E.EntityID ORDER BY X.[DATEADDED] DESC ) as [LastNoteAdded]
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
Left Join Appointment AT on Projects.ProjectID = AT.ProjectID
Left Join Staff S on S.StaffID=Projects.ProjectManagerID
Left Join Staff SJ on SJ.StaffID = JT.StaffID
Left Join JobMachine JM on JM.JobID= Projects.ProjectID
Left Join MachineDetails MD on MD.ModelTypeID=JM.MachineID
Left Join linkLookup LMJ on LMJ.linklookupid = MD.ModelTypeID and LMJ.Class='stocksubtype'
Left Join ProjContacts PC on PC.ProjectID =Projects.ProjectID and PC.IsHold = 0
Left Join ProjContacts PCH on PCH.ProjectID =Projects.ProjectID and PCH.IsHold = 1
Left Join Entitycontact ECH on ECH.EntitycontactID=PCH.EntitycontactID
Left Join Entitycontact ECC on ECC.EntitycontactID=PCH.EntitycontactID
LEFT JOIN (SELECT DocID, DocNo as [Sales Order Number] FROM Debtor_Master WHERE DocType LIKE 'Sales Order') DM ON DM.DocID = projects.FromDocID

     
GO