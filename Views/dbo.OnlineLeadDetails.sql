SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[OnlineLeadDetails]
AS
SELECT        ROW_NUMBER() OVER(ORDER BY LD.LeadID) AS [Key], LD.LeadID AS LeadID,EN.Company, EC.FirstName AS Firstname, EC.Surname, L.Value AS Status, Probability.Value AS Probability, LD.InitialAmount AS Value, EN.EntityID AS EntityID, EC.EntityContactID AS EntityContactID, L.LookupID AS StatusID, Probability.LookupID AS ProbabilityID

FROM            dbo.LeadDetails AS LD LEFT OUTER JOIN
                         dbo.Entity AS EN ON LD.EntityID = EN.EntityID LEFT OUTER JOIN
                         dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID LEFT OUTER JOIN
                         dbo.Lookup AS L ON LD.StatusID = L.LookupID LEFT OUTER JOIN
                         dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID

GO