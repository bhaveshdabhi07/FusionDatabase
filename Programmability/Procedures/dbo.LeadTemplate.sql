SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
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
EN.EntityID,
EN.Company,
EC.FirstName + ' ' +EC.Surname AS ContactName,
EC.Surname,
L.Value AS Status,
LF.Value AS LeadFromName,
SALREP.FirstName + ' ' + SALREP.Surname AS SalesRepname,
LD.SalesConsID as SalesRepID,
JD.Value AS JobTileName,
EC.Email AS Email,
ISNULL(EC.Cell, EN.Switchboard) AS Cell,
LD.ProductTypes AS ProductType,
LD.Products AS Products,
LD.LeadName,
(SELECT STUFF
((SELECT DISTINCT ', ' + StockDescription
FROM AccStock
WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
(SELECT STUFF
((SELECT DISTINCT ', ' + Value
FROM Lookup
WHERE LookupID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
FROM (SELECT CAST('<M>' + REPLACE(LD.ProductTypes, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
'NVARCHAR(MAX)'), 1, 2, '')) ProductTypeList,
D.Value as Division,
LD.Notes,
PS.Value as ProspectStage,
ISNULL(EC.Phone1, EN.comptel) AS Tel,
LD.InitialAmount as [Value],
PRESALREP.Firstname + ' ' + PRESALREP.Surname as PreSalesName,
TELSALREP.Firstname + ' ' + TELSALREP.Surname as TeleSalesName,
LDGEN.Firstname + ' ' + LDGEN.Surname as LeadGeneratorName,
I.Value as IndustryName,
PRB.Value as Probability,
SR.Value as RegionName,
T.Value as [Type],
ST.Value as [SubType],
AB.Value as ABCCat,
p.ProjectNum + ' ' +  p.ProjectName as ProjectName,
LD.DateCreated,
RR.Value as RejectReason,
RSR.Value as RejectSubReason,
NT.Description as LostComments,
M.MachineDescription as Machine,
CT.Value as EntityType,
CST.Value as EntitySubType,
u.FirstName + ' ' + u.Surname as CreatedByName,
LD.ExpectedCloseDate
FROM dbo.LeadDetails AS LD
LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID
LEFT OUTER JOIN dbo.Staff AS PRESALREP ON LD.SalesPresalesID = PRESALREP.StaffID
LEFT OUTER JOIN dbo.Staff AS LDGEN ON LD.SaleLeadID = LDGEN.StaffID
LEFT OUTER JOIN dbo.Staff AS TELSALREP ON LD.SalesTeleID = TELSALREP.StaffID
LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
LEFT OUTER JOIN dbo.Lookup AS D ON LD.DivisionID = D.LookupID
LEFT OUTER JOIN dbo.Lookup AS PS ON LD.ProspectStageID = PS.LookupID
LEFT OUTER JOIN dbo.Lookup AS I ON EC.IndustryID = I.LookupID
LEFT OUTER JOIN dbo.Lookup AS PRB ON LD.ProbabilityID = PRB.LookupID
LEFT OUTER JOIN dbo.Lookup AS SR ON LD.Sales_Region = SR.LookupID
LEFT OUTER JOIN dbo.Lookup AS T ON LD.EntityTypeID = T.LookupID
LEFT OUTER JOIN dbo.LinkLookup AS ST ON LD.EntitySubTypeID = ST.LinkLookupID
LEFT OUTER JOIN dbo.Lookup AS AB ON LD.ABCCatID = AB.LookupID
LEFT OUTER JOIN dbo.Lookup AS CT ON EN.EntityTypeID = CT.LookupID
LEFT OUTER JOIN dbo.LinkLookup AS CST ON EN.entitysubtypeid = CST.LinkLookupID
LEFT OUTER JOIN dbo.Users as u on LD.CreatedBy = u.UserID
LEFT OUTER JOIN dbo.Projects as p on LD.LeadID = p.LeadID
LEFT OUTER JOIN dbo.Lookup AS RR ON LD.RejectReasonID = RR.LookupID
LEFT OUTER JOIN dbo.LinkLookup AS RSR ON LD.RejectSubReasonID = RSR.LinkLookupID
LEFT OUTER JOIN dbo.Notes AS NT ON LD.LeadID = NT.LeadID AND NT.NoteID = (Select MAX(NoteID) From dbo.Notes) 
LEFT OUTER JOIN dbo.LeadMachine AS LM ON LM.LeadID = LD.LeadID 
LEFT OUTER JOIN dbo.MachineDetails AS M ON M.MachineConfigID = LM.MachineID
where Ld.LeadID = @LeadId
END
GO