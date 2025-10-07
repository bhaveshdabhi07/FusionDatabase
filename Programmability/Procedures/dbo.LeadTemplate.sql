SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[LeadTemplate]
@LeadId int= null
AS
/***************************************************************************
Created by        :     Hemanshu
Created date      :     12/04/2019
Last modified by  :     Dylan	
Last modified     :     2024/10/21
***************************************************************************/
BEGIN
select 
	LD.LeadID AS LeadID,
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
	NTD.Description as LostComments,
	M.MachineDescription as Machine,
	CT.Value as EntityType,
	CST.Value as EntitySubType,
	u.FirstName + ' ' + u.Surname as CreatedByName,
	LD.ExpectedCloseDate
FROM LeadDetails LD
LEFT JOIN Entity EN 
	ON LD.EntityID = EN.EntityID
LEFT JOIN Staff PRESALREP 
	ON LD.SalesPresalesID = PRESALREP.StaffID
LEFT JOIN Staff LDGEN 
	ON LD.SaleLeadID = LDGEN.StaffID
LEFT JOIN Staff TELSALREP 
	ON LD.SalesTeleID = TELSALREP.StaffID
LEFT JOIN Staff SALREP 
	ON LD.SalesConsID = SALREP.StaffID
LEFT JOIN EntityContact EC 
	ON LD.EntityContactID = EC.EntityContactID
LEFT JOIN Lookup L 
	ON LD.StatusID = L.LookupID
LEFT JOIN Lookup LF 
	ON LD.LeadFromID = LF.LookupID
LEFT JOIN Lookup JD 
	ON EC.JobTitle = JD.LookupID
LEFT JOIN Lookup D 
	ON LD.DivisionID = D.LookupID
LEFT JOIN Lookup PS 
	ON LD.ProspectStageID = PS.LookupID
LEFT JOIN Lookup I 
	ON EC.IndustryID = I.LookupID
LEFT JOIN Lookup PRB 
	ON LD.ProbabilityID = PRB.LookupID
LEFT JOIN Lookup SR 
	ON LD.Sales_Region = SR.LookupID
LEFT JOIN Lookup T 
	ON LD.EntityTypeID = T.LookupID
LEFT JOIN LinkLookup ST 
	ON LD.EntitySubTypeID = ST.LinkLookupID
LEFT JOIN Lookup AB 
	ON LD.ABCCatID = AB.LookupID
LEFT JOIN Lookup CT 
	ON EN.EntityTypeID = CT.LookupID
LEFT JOIN LinkLookup CST 
	ON EN.entitysubtypeid = CST.LinkLookupID
LEFT JOIN Users u 
	on LD.CreatedBy = u.UserID
LEFT JOIN Projects p 
	on LD.ProjectID = p.ProjectID
LEFT JOIN Lookup RR 
	ON LD.RejectReasonID = RR.LookupID
LEFT JOIN LinkLookup RSR 
	ON LD.RejectSubReasonID = RSR.LinkLookupID
LEFT JOIN (SELECT MAX(NoteID) as NoteID, LeadID FROM Notes GROUP BY LeadID) NT 
	ON LD.LeadID = NT.LeadID
LEFT JOIN Notes NTD
	ON NTD.NoteID = NT.NoteID 
LEFT JOIN LeadMachine LM 
	ON LM.LeadID = LD.LeadID 
LEFT JOIN MachineDetails M 
	ON M.MachineConfigID = LM.MachineID
where Ld.LeadID = @LeadId
END
GO