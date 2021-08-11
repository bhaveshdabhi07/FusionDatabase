SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create VIEW [dbo].[GetStaffDetails] as
SELECT
  S.StaffID,
  LBusUnit.Value AS [Business Unit],
  LLoc.Value AS [Location],
  ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname, '')  AS [Staff Name],
  LPos.Value AS [Designation],
  ISNULL(SReview.Firstname,'') + ' ' + ISNULL(SReview.Surname,'') AS [Review Senior],
  dbo.GetProjectsLinkedToStaff(S.StaffID) AS [Projects],
  dbo.GetResourcesLinkedToProjectsOfStaff(S.StaffID) AS [Other Resources on Projects]
FROM Staff S
LEFT JOIN Lookup LBusUnit ON LBusUnit.LookupID = S.JobDepartment
LEFT JOIN Lookup LPos ON LPos.LookupID = S.position
LEFT JOIN Staff SReview ON SReview.StaffID = S.reviewerStaffID
LEFT JOIN Lookup LLoc ON LLoc.LookupID = S.HRLocation

GO