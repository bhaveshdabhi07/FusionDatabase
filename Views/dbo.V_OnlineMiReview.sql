SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_OnlineMiReview]
AS
SELECT        ROW_NUMBER() OVER (ORDER BY RS.StaffID) AS [Key], RS.ReviewMemberID AS ReviewID, BusUnit.Value AS BusinessUnit, S.Firstname + ' ' + S.Surname AS StaffName, R.ReviewName AS ReviewName, 
S.StaffID AS StaffID, R.StartDate AS StartDate, R.EndDate AS EndDate, CONVERT(varchar, R.StartDate, 111) AS Date, RS.ReviewID AS ReviewMainID, Stat.Status AS ReviewStatus, Stat.Comments AS Comments, 
Stat.StaffID AS ReviewStatusStaffID, R.Source AS Source
FROM            ReviewStaff RS LEFT JOIN
                         Staff S ON RS.StaffID = S.StaffID LEFT JOIN
                         Lookup BusUnit ON S.JobDepartment = BusUnit.LookupID LEFT JOIN
                         Review R ON RS.ReviewID = R.ReviewMainID LEFT JOIN
                         ReviewStatus Stat ON Stat.ReviewID = RS.ReviewID AND Stat.StaffID = RS.StaffID

GO