SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_ENTITY_ADDRESS]
AS
SELECT EntityAddressID, EntityID, AddressType,
isnull(Address1, '') + ' ' + isnull(Address2, '') + ' ' + isnull(Address3, '') + ' ' + isnull(City, '') + ' ' + isnull(Country, '')  AS [FullAddress],
Address1, Address2, Address3, City, Region, Code, Country, State, TempID
FROM Entityaddress
WHERE AddressType LIKE '%Physical%' or AddressType LIKE '%Postal%'

GO