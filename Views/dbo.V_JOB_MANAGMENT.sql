SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_JOB_MANAGMENT]
AS
SELECT DISTINCT
    Projects.ProjectID
,Projects.ProjectID AS JobNo
,Projects.EntityID
,Projects.EntityContactID
    ,Projects.TicketID
,eh.Company AS HoldingCompany
,Projects.AddEntityID, e.Company
,Projects.ProjectName AS JobName
    ,ls.LookupID AS StateID
,ls.Value AS State
,l.LookupID AS JobTypeID
,l.Value AS JobType
,Projects.ProjectManagerID
,Projects.technicianID
,Projects.DivID AS DivisionID
,CONVERT(varchar, PDS.[Start Date], 101) AS StartDate
,CONVERT(varchar, PDE.[End Date], 101) AS EndDate
,ISNULL(A.NoAppts, 0) AS NoofAppointments
,Projects.EscalationId
,Projects.ClientPO
,Projects.ProjectNotes
,Projects.CompletionNotes
,Projects.IsComplete
,Projects.DateAdded
,Projects.CreatedBy AS CreatedByID
,U.FirstName + ' ' + U.Surname AS CreatedBy
,Projects.ReleaseDate
,Projects.DateManufactured
,Projects.ManufacturingTime
,Projects.CustomerDueDate
,Projects.isJob
,Projects.QuoteAccepted
,Projects.OrderNumber
,Projects.FullName
,Projects.SignOffDate
,CAST(Projects.Signature AS BINARY(7000)) AS [Signature]
,Projects.IsApproved
,Projects.Designation
,Projects.Fnumber
,CEM.DocID AS QuoteID
FROM Projects
LEFT JOIN EntityContact ON EntityContact.EntityContactID = Projects.EntityContactID
LEFT JOIN ProjectState AS p ON p.ProjectStateID = Projects.ProjectStateID
LEFT JOIN Entity AS eh ON eh.EntityID = Projects.EntityID
LEFT JOIN Entity AS e ON e.EntityID = Projects.AddEntityID
LEFT JOIN Modules AS m ON m.ProjectID = Projects.ProjectID
LEFT JOIN Timesheet AS t ON t.ModuleID = m.ModuleID
LEFT JOIN Lookup AS l ON l.LookupID = Projects.ProjectTypeID
LEFT JOIN (SELECT     ProjectID, MIN(ProjDate) AS [Start Date] FROM ProjectDates GROUP BY ProjectID) AS PDS ON Projects.ProjectID = PDS.ProjectID
LEFT JOIN (SELECT ProjectID, MAX(ProjDate) AS [End Date] FROM ProjectDates AS ProjectDates_1 GROUP BY ProjectID) AS PDE ON Projects.ProjectID = PDE.ProjectID
LEFT JOIN Lookup AS ls ON ls.LookupID = Projects.ProjectStateID
LEFT JOIN (SELECT     COUNT(AppointmentID) AS NoAppts, ProjectID FROM Appointment WHERE (ProjectID IS NOT NULL) GROUP BY ProjectID) AS A ON Projects.ProjectID = A.ProjectID
LEFT JOIN Users AS U ON U.UserID = Projects.CreatedBy
LEFT JOIN COST_ESTIMATE_MASTER CEM ON CEM.ProjectID = Projects.ProjectID
WHERE (ISNULL(Projects.isJob, 0) = 1)
GO