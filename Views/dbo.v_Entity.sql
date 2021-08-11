SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[v_Entity]
AS
Select e.EntityID, Company,e.EntityCreatorID, e.VendorNumber
      ,e.EntityUpdaterID,  ea.Region as Province, ea.Country, ea.City As Area, LegalName,Manualrating as ManualRating, Email, Switchboard, Fax, website, SalesConsID, l.value as [SalesConsultant], Comments,
accountnum, BusCatID, l2.value as [BusCategory], EntityTypeID, l3.value as [Type], EntityCategoryID, l4.value as [Category],
ABCCatID, l5.value as [ABCCategory], EntitySubTypeID
from entity e
left join lookup l on l.lookupid = e.salesconsid
left join lookup l2 on l2.lookupid = e.BusCatID
left join lookup l3 on l3.lookupid = e.EntityTypeID
left join lookup l4 on l4.lookupid = e.EntityCategoryID
left join lookup l5 on l5.lookupid = e.ABCCatID
left join entityaddress ea on ea.entityid = e.entityid and ea.entityaddressid = (select top 1 entityaddressid from entityaddress where entityid = e.entityid and addresstype like 'Phys%')
WHERE ISNULL(IsSupplier, 0) <> 1

GO