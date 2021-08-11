SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


--View 2



CREATE View [dbo].[vw_Ticket_sales]
as
SELECT distinct  top 100 percent 
      CONVERT(VARCHAR, P.DateAdded, 111) AS [Date Opened],
      ISNULL(P.ProjectID,'') As [Job Number],
      ISNULL(E.Company,'') AS [Client Name],
      ISNULL(EC.Firstname,'') + ' ' + ISNULL(EC.Surname,'') AS [Contact Name],
       ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS [Sales Rep],
      ISNULL(L.Value,'') As [Status]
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
      
ORDER BY
      --ISNULL(U.Firstname,'') + ' ' + ISNULL(U.Surname,''),
      CONVERT(VARCHAR, P.DateAdded, 111),
      ISNULL(L.Value,'')



GO