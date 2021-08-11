SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_OnlineReviewTable]
AS
SELECT ROW_NUMBER() OVER (ORDER BY RS.StaffID) AS [Key], RS.StaffID AS StaffID,RS.ReviewID AS ReviewID, RD.ReviewQuestion AS Question,RD.ReviewDesc AS Answer,
RD.weight AS Weight,Period.Value AS Period FROM ReviewStaff RS
LEFT JOIN ReviewDetails RD
ON RS.ReviewID = RD.ReviewMainID
LEFT JOIN Lookup Period
ON RD.PeriodID = Period.lookupid

GO