SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--view 1

CREATE View [dbo].[vw_Ticket_Billing]
as
-- billing report
SELECT distinct  top 100 percent 
      CONVERT(VARCHAR, P.DateAdded, 111) AS [Date Opened],
      ISNULL(P.ProjectID,'') AS [Job Number],
      ISNULL(E.Company,'') As [Client Name],
      ISNULL(EC.Firstname,'') + ' ' + ISNULL(EC.Surname,'') As [Contact Name],
      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS [Sales Rep],
      ISNULL(L.Value,'') AS [Status],
      ISNULL(U.Firstname,'') + ' ' + ISNULL(U.Surname,'') AS [Changed By]
FROM Projects P
LEFT JOIN Entity E
      On E.EntityID = P.entityID
LEFT JOIN projContacts PC
      On PC.ProjectID = P.ProjectID AND
            PC.Ishold = 1
LEFT JOIN EntityContact EC
      On Ec.EntityContactID = PC.EntityContactID
LEFT JOIN Lookup L
      On L.Class = 'ProjectState' AND 
            L.lookupID = P.ProjectStateID
LEFT JOIN JobStatus_Log JSL
      On JSL.JobID = P.ProjectID AND
            JSL.CurrentStatus = l.Value
LEFT JOIN USers U
      On U.UserID = JSL.UserID
  Left Join Staff S on S.StaffID = P.SalesRepID
WHERE 
      L.Value LIKE 'Sent for billing%'
order by CONVERT(VARCHAR, P.DateAdded, 111) asc


GO