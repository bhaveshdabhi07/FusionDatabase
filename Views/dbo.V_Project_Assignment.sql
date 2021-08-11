SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_Project_Assignment] as 

 

SELECT 
E.Company AS [Client],
P.ProjectName AS [Project Name],
M.ModuleName AS [Module Name],
STK.StockCode AS [Stock Code],
STK.StockDescription AS [Stock Description],
S.Firstname + ' ' + S.Surname as [Assignee],
--SM.Firstname + ' ' + SM.Surname AS [Whole Project Project Manager],
SPM.Firstname + ' ' + SPM.Surname AS [Project Manager]
FROM Projects P
LEFT JOIN (SELECT EntityID, Company FROM Entity) E ON E.EntityID = P.EntityID
LEFT JOIN (SELECT * FROM Modules) M ON P.ProjectID = M.ProjectID
LEFT JOIN (SELECT * FROM ModuleAssignees) MA ON M.ModuleID = MA.ModuleID
LEFT JOIN (SELECT Staffid, firstname, Surname from Staff) S ON MA.StaffId = S.StaffID
LEFT JOIN (SELECT StockID, StockCode, StockDescription FROM AccStock) STK ON M.StockID =STK.StockID
LEFT JOIN (SELECT StaffID, Firstname, Surname FROM Staff)SM ON P.ProjectManagerID = SM.StaffID
LEFT JOIN (SELECT TeamID, ProjectID FROM Project_Teams)P_T ON P_T.ProjectID = P.ProjectID
LEFT JOIN (SELECT TeamID, ProjectManagerID FROM ProjectTeam )PT ON PT.TeamID = P_T.TeamID
LEFT JOIN (SELECT StaffID, firstname,Surname FROM Staff) SPM ON PT.ProjectManagerID = SPM.StaffID

GO