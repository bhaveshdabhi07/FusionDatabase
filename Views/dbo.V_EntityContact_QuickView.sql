SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_EntityContact_QuickView]
AS
SELECT 
	EC.entitycontactid
	,ISNULL(EC.FirstName,'') AS [FirstName]
	,ISNULL(EC.Surname,'') as [Surname]
	,ISNULL(EC.FirstName,'') + ' ' + ISNULL(Surname,'') AS [FullName]
	,ISNULL(EC.Email,'')  AS [Email]
	,ISNULL(EC.Phone1,'') AS [Phone1]
	,ISNULL(EC.Cell,'') AS [Cell]
	,ISNULL(EC.EntityID,0) AS [EntityID]
	,ISNULL(EC.IsSupplier,0) AS [IsSupplier]  
	,E.Company
	,E.LegalName
FROM EntityContact EC
LEFT JOIN (SELECT ISNULL(EntityID,0) AS [EntityID],ISNULL(Company,'') AS [Company],ISNULL(LegalName,'') AS [LegalName] from Entity) E ON E.EntityID = EC.EntityID
where isnull(FirstName,'') <> ''
 AND isnull(Surname,'') <> '' 
GO