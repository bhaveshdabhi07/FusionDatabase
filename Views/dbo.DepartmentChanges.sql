SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[DepartmentChanges] 
AS
  SELECT 
       ISNULL(S.FirstName,'') + ' ' + ISNULL(S.Surname,'') AS [Staff Member],
       (SELECT Top 1 Value FROM Lookup WHERE LookupID = SL.ChangedFromDeptID) AS [Changed From],
       (SELECT Top 1 Value FROM Lookup WHERE LookupID = SL.ChangedToDeptID) AS [Changed To],
       CONVERT(VARCHAR, SL.DateChanged, 111) AS [Date Changed],
       CONVERT(VARCHAR, SL.EffectiveDate, 111) AS [Effecticve Date]
  FROM staff_log SL
  LEFT JOIN Users U ON U.UserID = SL.UserID 
  LEFT JOIN Staff S ON S.StaffID = SL.StaffID
GO