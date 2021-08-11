SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

-- view 3



CREATE view [dbo].[vw_Overdue_Tickets_Reports]
as


--Overdue Report
SELECT distinct  top 100 percent 
      CONVERT(VARCHAR, P.DateAdded, 111) AS [Date Opened],
      ISNULL(p.Projectid,'') AS [Job Number],
      ISNULL(E.Company,'') As [Client Name],
      ISNULL(EC.Firstname,'') + ' ' + ISNULL(EC.Surname,'') As [Contact Name],
      ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') AS [Sales Rep],
      ISNULL(L.Value,'') AS [Status]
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
  Left Join Staff S on S.StaffID = P.SalesRepID
WHERE 
      L.Class = 'ProjectState' AND L.Value Like '%Overdue%'
     order by CONVERT(VARCHAR, P.DateAdded, 111) asc


GO