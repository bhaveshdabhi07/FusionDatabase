SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[Elmecair_Jobs]
AS
SELECT
 E.Company as [Premises],
 St.value as [Service Status],
 ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') as [Contact] ,
 E1.Company as [Client Name],
 E1.EntityID,
 ISNULL(EC1.FirstName,'') + ' ' + ISNULL(EC1.Surname,'') as [Client Contact] ,
 CONVERT(VARCHAR, PD.ProjDate, 111) as [Service Date] ,
 T.Reference as [Call Log],
 P.ProjectName as [Serv Sheet],
 ISNULL(S.Firstname, '') + ' ' + ISNULL(S.Surname, '') as [Technician],
 N.Notes as [Defect Description],
 P.ProjectNotes as [Job Details],
 P.CompletionNotes as [Completion Notes],
 PS.ProjectState as [Status],
 L.Value as [Job Type],
 T.TicketType as [Ticket Type],
 T.CurrentStatus [Current Call Status],
 T.ProbType as [Problem Type],
 T.tMessage as [Problem Details],
 T.ResolutionType as [Resolution Type],
 T.tResults as [Resolution Details],
 T.CallType as [Call Type],
 P.ClientPO as [Client Order Number],
 MD.Serialno as [Serial No.],
 MD.Licenceno as [Floor],
 MD.Framalink as [Unit Number],
 MD.CDNo as Location,
 DATENAME(MONTH, PD.ProjDate) as [MONTH],
 YEAR(PD.ProjDate) as [YEAR],
 isnull(LJ.Machine,'') as [Machine],
 isnull(LM.Machine,'') as [Machine Model],
 Js.[Total Ex.] as [Total Ex.],
 Js.[Total Incl.] as [Total Incl.],
 MD.MachineConfigID as [Machine No],
 T.TicketID as [Ticket No]
FROM Tickets T
LEFT JOIN Projects P ON P.TicketID = T.ticketID
LEFT JOIN Entity E ON E.EntityID = p.EntityID 
LEFT JOIN ProjContacts PC ON PC.ProjectID = P.ProjectID AND PC.JobContID = (SELECT TOP 1 JobContID FROM ProjContacts WHERE ProjectID = P.ProjectID)
 AND PC.IsHold = 1
LEFT JOIN EntityContact EC ON EC.EntityContactID = PC.EntityContactID 
LEFT JOIN Entity E1 ON E1.EntityID = p.AddEntityID 
LEFT JOIN ProjContacts PC1 ON PC1.ProjectID = P.ProjectID AND PC1.JobContID = (SELECT TOP 1 JobContID FROM ProjContacts WHERE ProjectID = P.ProjectID)
 AND PC1.IsHold = 1
LEFT JOIN EntityContact EC1 ON EC1.EntityContactID = PC1.EntityContactID 
LEFT JOIN ProjectDates PD ON PD.ProjectID = P.ProjectID AND PD.ProjDateID = (SELECT Top 1 ProjDateID FROM ProjectDates WHERE ProjectID = P.ProjectID AND ISNULL(isStartEndDate, 0) = 1)
LEFT JOIN Notes N ON N.ProjectID = P.ProjectID AND N.NoteID = (SELECT TOP 1 NoteID FROM Notes WHERE ProjectID = P.ProjectID AND [Subject] = 'Defect') 
LEFT JOIN ProjectState PS ON PS.ProjectStateID = P.ProjectStateID 
LEFT JOIN Lookup L ON L.LookupID = P.ProjectTypeID 
LEFT JOIN Staff S ON S.StaffID = P.ProjectManagerID 
LEFT JOIN JobMachine JM ON JM.JOBID = P.ProjectID 
LEFT JOIN MachineDetails MD ON MD.MachineConfigID = JM.MachineID
Left Join(select  L.LookupID,LP.linklookupID as ID,L.value as Machine from lookup L Left Join linklookup LP on L.LookupID = LP.LinkedTO) LJ 
on LJ.ID =MD.ModelTypeID
Left Join (select LinkLookupID ,value as Machine from LinkLookup  ) LM on LM.LinkLookupID=MD.ModelTypeID
left join (select CONVERT(VARCHAR, CAST(SUM(ISNULL(PriceEx,0) * ISNULL(QTY, 1)) as MONEY),1) as [Total Ex.] ,CONVERT(VARCHAR, CAST(SUM((ISNULL(PriceEx,0) * ISNULL(QTY, 1)) * ((ISNULL(Tax,1) / 100) + 1)) as MONEY),1) as [Total Incl.] ,ProjectID as PID from job_stock group by projectid) js on js.PID = P.ProjectID
left join Lookup St on ST.LookupID=P.ProjectStateID

group by St.value,E.Company,EC.FirstName,EC.Surname,E1.Company,E1.EntityID,EC1.FirstName,EC1.Surname,PD.ProjDate,T.Reference
,P.ProjectName,S.Firstname,S.Surname,N.Notes,P.ProjectNotes,P.CompletionNotes,PS.ProjectState,L.Value,T.TicketType,T.CurrentStatus,
T.ProbType,T.tMessage,T.ResolutionType,T.tResults,T.CallType,P.ClientPO,MD.Serialno,MD.Licenceno,MD.Framalink,MD.CDNo,LJ.Machine
,LM.Machine,MD.MachineConfigID,T.ticketID, Js.[Total Ex.] ,Js.[Total Incl.] 



GO