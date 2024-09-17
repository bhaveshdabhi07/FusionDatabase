SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_OnlineCompaniesListView]
AS

--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--Created By    : 
--Created Date  :
--Modified By   : Bhavesh Dabhi
--Modidied Date : 2024/06/26
--Comment		: Added MachineID and Machine column from new MachineLink table
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

SELECT
	E.EntityID,
	E.LegalName,
	E.IsSupplier, 
	E.Switchboard, 
	E.comptel, 
	E.website,
	E.Email, 
	ET.Value AS Type, 
	Buscat.Value AS Buscat, 
	E.entitysubtypeid, 
	EST.Value AS SubType, 
	E.accountnum AS AccountNo, 
	E.SalesConsID,
    SALREP.Firstname + ' ' + SALREP.Surname AS SalesCons,
	SALREP1.StaffPicture as SaleRepPicture,
    E.ABCCatID, 
    ABC.Value AS ABC,
    E.IndustryID,
    Ind.Value AS Industry, 
    Acc.Value AS AccountStatus, 
	Acc.Colour AS AccountStatusColor,
    E.Company, 
    E.EntityTypeID, 
    E.BusCatID,
    E.InActive AS Active,
    E.AlternateCompanyID, 
    HC.Company as AlternateCompany, 
    E.Fax,
    E.Comments,
    E.DateAdded,
    E.DateModified,
	E.SalesSolutionID,
	E.SalesTeleID,
	E.SalesValueID,
	VALUEADDREP.Firstname + ' ' + VALUEADDREP.Surname AS ValueAddRep, 
	VALUEADDREP1.StaffPicture as ValueAddPicture,
	TELESALESREP.Firstname + ' ' + TELESALESREP.Surname AS TeleSalesRep,
	TELESALESREP1.StaffPicture as TeleSalesPicture,
	SOLREP.Firstname + ' ' + SOLREP.Surname AS SolutionRep,
	SOLREP1.StaffPicture as SolRepPicture,
	STUFF((SELECT ', ' + cast(l.Value as varchar(200))
		FROM EntityDivision ed join Lookup l on ed.DivisionID = l.LookupID where ed.EntityID = E.EntityID
		FOR XML PATH ('')), 1, 1, '') as Divisions,
	ECT.FirstName + ' ' + ECT.Surname as DefaultContact,
	
	LPC.Value as DefaultPriceCategory,
	E.VATnum,
	ACT.TaxTypeName as TaxType,
	E.VATexemptNum,
	E.compregnum,
	Convert(varchar(50),E.CreditLimit) as CreditLimit,
	EC.FirstName + ' ' + EC.Surname as AccountTo,
	LPT.Value as PaymentTerms,
	E.DynamicsAccNo,
	E.DynamicsAccNo2,
	E.DynamicsAccNo3,
	E.DynamicsAccNo4,
	E.SalesRegionID,
	E.ReportCategoryID,
	RC.Value as ReportCategory,
	E.LastContactedDate,
	EAD.GPSDirection,
	E.AccStatID,
	E.EntityCreatorID,
	E.TypeID,
	CT.Value as CompanyType,
	machineLink.MachineConfigID as MachineID,
	ISNULL(mchine.Serialno + ' - ','') + mchine.MachineDescription as Machine
FROM Entity AS E 
LEFT JOIN Lookup AS ET 
	ON E.EntityTypeID = ET.LookupID 
LEFT JOIN LinkLookup AS EST 
	ON E.entitysubtypeid = EST.LinkLookupID 
LEFT JOIN Lookup AS Buscat 
	ON E.BusCatID = Buscat.LookupID 
LEFT JOIN Lookup AS ABC 
	ON E.ABCCatID = ABC.LookupID 
LEFT JOIN Lookup AS Acc 
	ON E.AccStatID = Acc.LookupID 
LEFT JOIN Lookup AS Ind 
	ON E.IndustryID = Ind.LookupID 
	
--Dylan 2019/02/13 changed this to use staff ID (which is correct, if you want to chnage it, contact me first)

LEFT JOIN Users AS SALREP 
	ON E.SalesConsID = SALREP.StaffID 
LEFT JOIN Staff AS SALREP1 
	ON SALREP.StaffID = SALREP1.StaffID 
LEFT JOIN Users AS VALUEADDREP 
	ON E.SalesValueID = VALUEADDREP.StaffID 
LEFT JOIN Staff AS VALUEADDREP1 
	ON VALUEADDREP.StaffID = VALUEADDREP1.StaffID 
LEFT JOIN Users AS TELESALESREP 
	ON E.SalesTeleID = TELESALESREP.StaffID 
LEFT JOIN Staff AS TELESALESREP1 
	ON TELESALESREP.StaffID = TELESALESREP1.StaffID 
LEFT JOIN Users AS SOLREP 
	ON E.SalesSolutionID = SOLREP.StaffID
LEFT JOIN Staff AS SOLREP1 
	ON SOLREP.StaffID = SOLREP1.StaffID 
LEFT JOIN Entity AS HC 
	ON E.AlternateCompanyID = HC.EntityID
	
LEFT JOIN Lookup LPC
	ON LPC.LookupID = E.PriceListID
LEFT JOIN AccTaxType ACT
	ON ACT.TaxTypeID = E.TaxTypeID
LEFT JOIN EntityContact EC
	ON EC.EntityContactID = E.InvoiceTo
LEFT JOIN Lookup LPT
	ON LPT.LookupID = E.PaymentTerms
LEFT JOIN Lookup RC
	ON RC.LookupID = E.ReportCategoryID
LEFT JOIN Lookup CT
	ON E.TypeID = CT.LookupID
LEFT JOIN EntityContact ECT
	ON ECT.isDefaultContact = 1 AND ECT.EntityID = E.EntityID
LEFT JOIN MachineLink machineLink
	ON E.EntityID = machineLink.Entity_EntityID
LEFT JOIN MachineDetails mchine
	ON machineLink.MachineConfigID = mchine.MachineConfigID
LEFT JOIN (SELECT        
E.EntityID
,(select top 1 Address5 from EntityAddress a where (a.AddressType = 'GPS') and E.EntityID = a.EntityID) AS GPSDirection
FROM dbo.Entity AS E) EAD on E.EntityID = EAD.EntityID
WHERE (E.Company IS NOT NULL) AND (E.Company <> '')
GO