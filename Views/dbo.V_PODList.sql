SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_PODList]
AS
SELECT DM.DocID,
      ISNULL(E.Company,'') AS [Client Name],
      ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'') AS [Contact Name],
      DM.[Address], 
      DM.City, 
      DM.region, 
      DM.Code, 
      DM.Country,
      CONVERT(VARCHAR,DM.DateCompleted,111) AS [Delivery Date],
      DM.ClientPO,
	  DM.CareofID
FROM DEBTOR_MASTER DM
LEFT JOIN Entity E ON E.EntityID = DM.EntityID
LEFT JOIN EntityContact EC ON EC.EntityID = E.EntityID AND EC.EntityContactID = DM.AttentionOf
--LEFT JOIN (SELECT MAX(EntityAddressID) AS ID, EntityID FROM EntityAddress WHERE AddressType = 'Delivery' GROUP BY EntityID) EAT ON EAT.EntityID = DM.EntityID
--LEFT JOIN EntityAddress EA ON EA.EntityAddressID = EAT.ID

WHERE DM.DocType = 'dispatch note' AND (DM.ClientReceived <> 1 OR DM.ClientReceived IS NULL)
GO