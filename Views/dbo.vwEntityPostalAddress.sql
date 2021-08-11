SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create view [dbo].[vwEntityPostalAddress] as
SELECT     MAX(EntityAddressID) AS entityaddressid, EntityID
FROM         dbo.EntityAddress
WHERE     (AddressType LIKE 'postal')
GROUP BY EntityID

GO