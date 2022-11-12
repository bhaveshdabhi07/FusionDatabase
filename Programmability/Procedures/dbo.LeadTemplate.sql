SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[LeadTemplate]
@LeadId int= null
AS
/***************************************************************************

Created by        :     Hemanshu
	
Created date      :     12/04/2019

Last modified by  :     

Last modified     :     

 

***************************************************************************/
BEGIN
select LD.LeadID AS LeadID,
EN.Company,
EC.FirstName + ' ' +EC.Surname AS ContactName,
EC.Surname,
L.Value AS Status,
LF.Value AS LeadFromName,
SALREP.FirstName + ' ' + SALREP.Surname AS SalesRepname,
LD.SalesConsID as SalesRepID,
JD.Value AS JobTileName,
EC.Email AS Email,
ISNULL(EC.Phone1, EN.Switchboard) AS Tel,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
LD.LeadName,
(SELECT STUFF
((SELECT DISTINCT ', ' + StockDescription
FROM AccStock
WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
D.Value as Division,
LD.Notes,
PS.Value as ProspectStage
FROM dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
LEFT OUTER JOIN dbo.Lookup AS D ON LD.DivisionID = D.LookupID
LEFT OUTER JOIN dbo.Lookup AS PS ON LD.ProspectStageID = PS.LookupID
where Ld.LeadID = @LeadId
END
GO