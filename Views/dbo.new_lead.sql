SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[new_lead] AS
SELECT ec.FirstName,
    ec.Surname,
ec.Email,
ec.Cell,
e.Company,
ld.Notes
FROM Entity e, EntityContact ec, LeadDetails ld
WHERE ec.EntityID = e.EntityID
AND ec.EntityID = ld.EntityID

GO