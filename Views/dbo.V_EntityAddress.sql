SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_EntityAddress]
AS
SELECT 
	EntityAddressID
	,EntityID
	,AddressType
	,isnull(Address1, '') + ' ' + isnull(Address2, '') + ' ' + isnull(Address3, '') + ' ' + isnull(City, '') + ' ' + isnull(Country, '')  AS [FullAddress]
	,Address1
	,Address2
	,Address3
	,City
	,Region
	,Code
	,Country
	,State
	,TempID
FROM Entityaddress
WHERE LTRIM(RTRIM(isnull(Address1, '') + ' ' + isnull(Address2, '') + ' ' + isnull(Address3, '') + ' ' + isnull(City, '') + ' ' + isnull(Country, ''))) <> ''



GO