SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create   View [dbo].[vw_Jobs_Completed]
as

SELECT distinct  top 100 percent 
      P.DateCompleted AS [Date Completed],
      ISNULL(P.ProjectID,'') As [Job Number],
      ISNULL(E.Company,'') AS [Client Name],
      ISNULL(EC.Firstname,'') + ' ' + ISNULL(EC.Surname,'') AS [Contact Name],
       ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') + ' - Complete' AS [Created by],
      ISNULL(L.Value,'') As [Job Status],
       [dbo].[jobtechlist](P.ProjectID) as [Job Technician] 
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
LEFT JOIN USers U
      On U.UserID = P.ModifiedBy
Left Join Staff S on S.StaffID =  U.StaffID
      
where CONVERT(VARCHAR, P.DateCompleted, 111)=Convert(varchar,dateadd(day,datediff(day,1,GETDATE()),0) ,111)
and isnull(P.IsComplete,0)=1
ORDER BY
      --ISNULL(U.Firstname,'') + ' ' + ISNULL(U.Surname,''),
      P.DateCompleted,
     ISNULL(L.Value,'')

GO