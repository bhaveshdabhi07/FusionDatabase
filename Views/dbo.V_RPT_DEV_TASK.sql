SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_DEV_TASK]
AS
SELECT 
    E.Company, 
P.ProjectName as [Project],
    M.ModuleName as [Module],
    Case WHEN isnull(isCancelled,0) = 1 then 'Canceled' 
         WHEN isnull(isComplete,0) = 1 AND isnull(isCancelled,0) = 0 THEN 'Completed'
         ELSE 'Open' END as [Status],
    [Assigned To],
    fName as [Form],
    [Description], 
    [Reason], 
    L.Value as [Type],
    isnull(EstimatedHours,0) as [Est. Hrs.]
FROM ClientActivityListItem CALI
LEFT JOIN (SELECT * FROM ClientActivityList) CAL 
ON CALI.ClientActivityListID = CAL.ClientActivityListID
LEFT JOIN (SELECT ProjectID, EntityID, ProjectName,ProjectTypeID FROM Projects) P
    ON CAL.ProjectID = P.ProjectID
LEFT JOIN (SELECT EntityID, Company FROM Entity) E
    ON P.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM Lookup WHERE Class = 'TaskType') L 
ON CALI.ChangeTypeID = L.LookupID
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Assigned To] FROM Users) U 
ON CALI.AssignedTo = U.UserID
LEFT JOIN Modules M 
ON M.ModuleID = CALI.ModuleID
LEFT JOIN (SELECT count(ClientActivityListItemID) as [ActCount],ClientActivityListID FROM ClientActivityListItem Group by ClientActivityListID) CAC
    ON CAL.ClientActivityListID = CAC.ClientActivityListID
LEFT JOIN (SELECT count(ClientActivityListItemID) as [CompActCount],ClientActivityListID FROM ClientActivityListItem WHERE isnull(IsComplete,0) = 1 Group by ClientActivityListID) CACC
    ON CAL.ClientActivityListID = CACC.ClientActivityListID
WHERE  ( isnull(CAL.isApproved,1) = 1)  AND  ((isnull(cast(compActCount as float),0) / isnull(cast(ActCount as float),1) ) * 100 <> 100)  AND [Assigned To] IS NOT NULL
AND E.company is not null
GO