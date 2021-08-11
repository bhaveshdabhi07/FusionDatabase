SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_TASK]
AS
SELECT DISTINCT
CAL.ClientActivityListID
,E.EntityID
,CAL.StatusID
,LS.Value AS [Status]
,CAL.CreatedBy
,cu.Creator
,AO.[AssignedTo]
,E.Company
,P.ProjectID
,P.ProjectName AS [Project]
,CAL.PriorityID
,PR.PriorityType AS [Priority]
,CAL.OwnerID
,O.[Owner]
,CAL.IssuedByID
,I.IssuedBy
,CAL.GeneralDescription
,[DateIssued]
,[StartDate]
,[DateDue]
,[DateFollowUp]
,Escalation
,[EstHrs]
,(isnull(cast(compActCount as float),0) / isnull(cast(ActCount as float),1) ) * 100 as [Progress]
,CAL.IsCompleted
,CAL.Approved
,CAL.OutOfSpec
,CAL.NeedInvoice
FROM ClientActivityList CAL
LEFT JOIN (SELECT ProjectID, EntityID, ProjectName FROM Projects) P ON CAL.ProjectID = P.ProjectID
LEFT JOIN (SELECT EntityID, Company FROM Entity) E ON P.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM Priority) PR ON CAL.PriorityID = PR.PriorityID
LEFT JOIN (SELECT * FROM Lookup) LS ON CAL.StatusID = LS.LookupID
LEFT JOIN (SELECT userID, isnull(firstname,'') + ' ' + isnull(Surname,'') As [Owner] FROM Users) O ON CAL.OwnerID= O.UserID
LEFT JOIN (SELECT userID, isnull(firstname,'') + ' ' + isnull(Surname,'') As [IssuedBy] FROM Users) I ON CAL.IssuedByID= I.UserID
LEFT JOIN (SELECT ClientActivityListID, SUM(ISNULL(EstimatedHours, 0)) AS [EstHrs] FROM ClientActivityListItem group by ClientActivityListID) CALI ON CAL.ClientActivityListID = CALI.ClientActivityListID
LEFT JOIN (SELECT count(ClientActivityListItemID) as [ActCount],ClientActivityListID FROM ClientActivityListItem Group by ClientActivityListID) CAC ON CAL.ClientActivityListID = CAC.ClientActivityListID
LEFT JOIN (SELECT count(ClientActivityListItemID) as [CompActCount],ClientActivityListID FROM ClientActivityListItem WHERE isnull(IsComplete,0) = 1 Group by ClientActivityListID) CACC ON CAL.ClientActivityListID = CACC.ClientActivityListID
--Last person assigned
LEFT JOIN (SELECT ClientActivityListID, max(AssignedTo) as [AssignedTo], max(ClientActivityListID) as [Most] FROM ClientActivityListItem Group By ClientActivityListID ) CALIAss ON CALI.ClientActivityListID = CALIAss.ClientActivityListID
LEFT JOIN (SELECT userID, isnull(firstname,'') + ' ' + isnull(Surname,'') As [AssignedTo] FROM Users) AO ON CALIAss.AssignedTo= AO.UserID
LEFT JOIN (SELECT userID, isnull(firstname,'') + ' ' + isnull(Surname,'') As [Creator] FROM Users) cu ON CAL.CreatedBy= cu.UserID
WHERE ISNULL(IsCompleted, 0) = 0

GO