SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[v_contacts]
AS
SELECT DISTINCT 
    e.EntityContactID, e.EntityID, C.Company, e.Title, ISNULL(e.FirstName, '') + ' ' + ISNULL(e.Surname, '') AS FullName, e.FirstName, e.Surname, e.JobTitle, e.Phone1, 
    e.Fax, e.Cell, e.EntityCategoryID, e.EntityTypeID, l.Value AS [Type], e.entitysubtypeid, ll.value as [SubType], e.SalesConsID, S.SalesConsultant, e.Email, e.Ext, e.Department, 
    e.IndustryID, e.DepartmentID, e.Address1, e.Address2, e.Address3, e.City, e.State, e.Code, e.Region, e.Country, e.poaddress1, e.poaddress2, e.poaddress3, e.pocity, 
    e.postate, e.pocode, e.poregion, e.pocountry, e.PhysicalAddrID, e.PostalAddrID
FROM dbo.EntityContact AS e 
LEFT OUTER JOIN (SELECT LookupID, Class, Value FROM dbo.Lookup WHERE (Class = 'type')) AS l ON l.LookupID = e.EntityTypeID 
LEFT OUTER JOIN (SELECT LinkLookupID, Class, Value FROM dbo.LinkLookup WHERE (Class = 'SubType')) AS ll ON ll.LinkLookupID = e.entitysubtypeid 
LEFT OUTER JOIN (SELECT StaffID, Firstname + ' ' + Surname AS SalesConsultant FROM dbo.Staff) S ON S.StaffID = e.SalesConsID 
LEFT OUTER JOIN dbo.Entity AS C ON C.EntityID = e.EntityID
WHERE (ISNULL(e.IsSupplier, 0) <> 1)
GO