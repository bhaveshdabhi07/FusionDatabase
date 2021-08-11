SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[v_suppliercontacts]
AS
SELECT 
	e.EntityContactID, 
	e.EntityID, 
	e.Company,
	e.Title, 
	e.FirstName + ' ' + e.SurName AS FullName,  
	e.FirstName, 
	e.SurName, 
	e.JobTitle, 
	e.Phone1, 
	e.Fax, 
	e.Cell, 
	e.EntityTypeID, 
	l.value as Type,  
	e.SalesConsID, 
	l1.value AS SalesConsultant, 
	e.Email, e.Ext, e.Department
FROM dbo.EntityContact AS e 
LEFT OUTER JOIN(select lookupid,class,value from dbo.Lookup where class = 'type') AS l ON l.LookupID =e.EntityTypeID
LEFT OUTER JOIN(select lookupid,class,value from dbo.Lookup where class = 'salescons') AS l1 ON l1.LookupID =e.SalesConsID
WHERE     (ISNULL(e.IsSupplier, 0) = 1)

GO