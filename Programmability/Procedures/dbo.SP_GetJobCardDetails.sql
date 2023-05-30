SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GetJobCardDetails]
@ProjectID int 
AS

-- Created By:			Unknown
-- Date Created:		Unknown

-- Last Modified By:	Mubin Saiyed
-- Last Modified Date:  2023-05-24
-- Comments			:	Added ReleaseDate,DateManufactured columns

SELECT getdate() AS [datetime]
     , convert(VARCHAR, getdate(), 106) AS docdate
     , convert(VARCHAR, getdate(), 106) AS todaydate
     , P.ProjectID AS jobno
     , P.ProjectID AS docno
	 , P.JobCode AS JobCode
     , P.TicketID AS ticketno
     , P.ProjectName AS jobname
	 , LPP.Value AS projpriority
     , E.Accountnum AS account
     , E.Company AS client
     , E.Company AS client1
     , E.compregnum as compregnum
     , P.Designation AS designation
     , P.FNumber AS fnumber
     , E.Vatnum AS clientvat
     , EC.Contact AS contact
     , EC.Contact AS contact1
     , EC.Email AS conEmail
     , EC.phone1 + CASE
                     WHEN len(isnull(EC.Cell, '')) > 0 THEN
                       ' / ' + isnull(Ec.Cell, '')
                     ELSE
                       ''
                   END AS telno
     , ISNULL(EC.Cell,'') AS cellno
     , E.fax AS Fax
     , E.Switchboard AS Tel
     , P.ClientPO AS refno
     , LD.value AS division
     , isnull(P.ProjectNotes, '') AS notes
     , isnull(P.ProjectNotes, '') AS notes1
     , P.CompletionNotes AS completionnotes
     , convert(VARCHAR, P.DateStart, 103) + ' ' + convert(VARCHAR, P.DateStart, 108) AS startdate
     , convert(VARCHAR, P.DateEnd, 103) + ' ' + convert(VARCHAR, P.DateEnd, 108) AS enddate
     , dbo.fnFormatNumber(ISNULL(P.ManufacturingTime,0.00)) AS jobtime
     , CONVERT(VARCHAR, P.CustomerDueDate, 103) AS CustomerDueDate
     , PS.value AS [status]
     , JT.value AS [type]
	 , JTS.value AS [subtype]
     , dbo.GetJobTechnicians(P.ProjectID) AS technician
     , isnull(PM.Firstname, '') + ' ' + isnull(PM.Surname, '') AS manager
     , ISNULL(JA.Address1,'') AS address1
     , ISNULL(JA.Address2,'') AS address2
     , ISNULL(JA.Address3,'') AS address3
     , ISNULL(JA.Region,'') AS region
     , ISNULL(JA.Code,'') AS code
     , ISNULL(JA.City,'') AS city
     , ISNULL(JA.Country,'') AS country
     , EAD.Address1 AS Deladdress1
     , EAD.Address2 AS Deladdress2
     , EAD.Address3 AS Deladdress3
     , EAD.Region AS Delregion
     , EAD.Code AS DelPcode
     , EAD.City AS DelPcity
     , EAD.Country AS DelPcountry
     , EAC.Address1 AS Daddress1
     , EAC.Address2 AS Daddress2
     , EAC.Address3 AS Daddress3
     , EAC.Region AS Dregion
     , EAC.Code AS Dcode
     , EAC.City AS Dcity
     , EAC.Country AS Dcountry
     , ltrim(rtrim(replace(replace(isnull(replace(EA.Address1, char(13), '') + char(13), '') + isnull(replace(EA.Address2, char(13), '') + char(13), '') + isnull(replace(EA.Address3, char(13), '') + char(13), '') + isnull(replace(EA.Code, char(13), '') + char(13), '') + isnull(replace(EA.city, char(13), '') + char(13), '') + isnull(replace(EA.country, char(13), ''), ''), char(13) + char(13), char(13)), char(13) + char(13), char(13)))) AS [address]
     , EAP.Address1 AS Paddress1
     , EAP.Address2 AS Paddress2
     , EAP.Address3 AS Paddress3
     , EAP.Region AS Pregion
     , EAP.Code AS Pcode
     , EAP.City AS Pcity
     , EAP.Country AS Pcountry
     , dbo.fnFormatNumber(isnull(JS.TotalEx, 0)) AS totalex
     , dbo.fnFormatNumber(isnull(JS.TotalDiscount,0)) AS discount
     , dbo.fnFormatNumber(isnull([PriceExStock], 0)) AS stockprice
     , dbo.fnFormatNumber(isnull([PriceExLabour], 0)) AS labourprice
     , dbo.fnFormatNumber(JS.TotalIncl - JS.TotalEx) AS totalvat
     , dbo.fnFormatNumber(JS.TotalIncl) AS totalincl
     , MDS.TownDie AS town
     , convert(VARCHAR, MDS.Instalationdate, 106) AS instalation
     , convert(VARCHAR, MDS.Guaranteedate, 106) AS guarantee
     , datename (MONTH, MDS.RMSDate) AS rms
     , MDS.MachineDescription as machinedescription
     , MDS.Serialno AS Serial
     , MDS.CostCentre AS costcentre
     , MDS.Valuesettings AS valuesetting
     , MDS.Options AS options
     , MDS.InterfaceScale AS interface
     , MDS.Licenceno AS Licenceno
     , isnull(lo.value, 'None') AS letter
     , isnull(lF.value, 'None') AS feeder
     , isnull(LMT.value, 'None') AS folder
     , isnull(LDT.value, 'None') AS model
     , isnull(LB.value, 'None') AS labels
     , isnull(LNK.value, 'None') AS ink
     , isnull(GT.value, 'None') AS Machinetype
     , dbo.ServiceM(MDS.MachineConfigID) AS servicing
     , P.QuoteAccepted AS quoteaccepted
     , P.OrderNumber AS ordernumber
     , P.FullName AS fullname
     , isnull(TT.TaxTypeName, '') AS exempt
     , convert(VARCHAR, P.SignOffDate, 111) AS signdate
     , isnull(PM.Firstname, '') + ' ' + isnull(PM.Surname, '') AS consultant
     , isnull(PM.Firstname, '') + ' ' + isnull(PM.Surname, '') AS salescons
     , isnull(PM.Firstname, '') + ' ' + isnull(PM.Surname, '') AS salescons1
     , isnull(PM.Email, '') AS semail
     , DS.CoRegNo AS compreg
     , DS.VatRegNo AS vatno
     , isnull(DS.ContactDetails, '') AS companycontact
     , isnull(DS.Emails, '') AS companymail
     , isnull(DS.Telephone, '') AS companytel
     , isnull(DS.Faxno, '') AS companyfax
     , DS.Terms AS terms
     , DS.Banking AS banking
     , DS.Footer AS footer
     , isnull(DS.URL, '') AS URL
     , isnull(PM.Email, '') AS semail1
     ,ISNULL (DM2.[Doc. No.],'') AS stockorder
     ,ISNULL(SSales.Firstname,'') + ' ' + ISNULL(SSales.Surname,'') AS companySalesCons
     ,ISNULL(SSales.Email,'') AS companySalesConsPersonalEmail
     ,ISNULL(SSales.BusinessEmail,'') AS companySalesConsBusinessEmail
     ,ISNULL(SSales.BusinessEmail2,'') AS companySalesConsBusinessEmail2
     ,MAX(DBO.GetEntityDivisions(E.EntityID)) AS Divisions
     ,MAX(DBO.GetEntityGroup(E.EntityID)) AS Groups
     ,Pmod.ModuleName	AS LinkModule
     ,MProj.ProjectName  AS LinkProject
     ,CAST(P.JobWeight as VARCHAR(10)) + '%' AS WeightPercentage
     ,P.DateCompleted AS DateCompleted
     ,ISNULL(UC.Firstname,'') + ' ' + ISNULL(UC.Surname,'') AS createdby
	 , P.DateAdded
	 , P.DateStart
	 , P.DateEnd
	 , ISNULL(UM.Firstname,'') + ' ' + ISNULL(UM.Surname,'') AS modifiedby
	 , P.DateModified
	 ,'' as Signature -- For Setting Signature on server method
	 , convert(VARCHAR, P.ReleaseDate, 103) + ' ' + convert(VARCHAR, P.ReleaseDate, 108) AS datereleased
     , convert(VARCHAR, P.DateManufactured, 103) + ' ' + convert(VARCHAR, P.DateManufactured, 108) AS datemanufactured
/*{signature}*/
FROM  Projects P
LEFT JOIN (SELECT EntityID, Company, VatNum, Switchboard, Fax, AccountNum, TaxTypeID, SalesConsID, compregnum FROM  Entity) E
                ON P.Entityid = E.Entityid
LEFT JOIN Staff SSales ON SSales.StaffID = E.SalesConsID
LEFT JOIN (SELECT * FROM JobAddress WHERE isJobtLocation = 1) JA
    ON JA.ProjectID = P.ProjectID
LEFT JOIN (SELECT * FROM Lookup WHERE class LIKE 'divisions') LD
                ON P.DivID = LD.Lookupid
LEFT JOIN (SELECT *  FROM EntityAddress) EA
                ON E.EntityID = EA.EntityID AND isnull(EA.IsDefault, 0) = 1
                /*AND EA.EntityAddressID = (SELECT Max(EntityAddressID) FROM EntityAddress where EntityID = P.EntityID AND AddressType like '%physical%')*/
LEFT JOIN (SELECT ProjectID, min(ProjDate) AS [StartDate] FROM ProjectDates  WHERE isnull(IsStartEndDate, 0) = 1  GROUP BY ProjectID) PDS
                ON P.ProjectID = PDS.ProjectID
LEFT JOIN (SELECT ProjectID, max(ProjDate) AS [EndDate] FROM ProjectDates WHERE isnull(IsStartEndDate, 0) = 1  GROUP BY ProjectID) PDE
                ON P.ProjectID = PDE.ProjectID
LEFT JOIN (SELECT * FROM ProjContacts) PC
    ON PC.JobContID = (SELECT min(JobContID) FROM ProjContacts WHERE ProjectID = P.ProjectID)
LEFT JOIN (SELECT EntityContactID, isnull(Firstname, '') + ' ' + isnull(Surname, '') AS [Contact], Phone1, fax, Cell, Email FROM EntityContact) EC
    ON PC.EntitycontactID = EC.Entitycontactid
LEFT JOIN (SELECT * FROM  Lookup WHERE class LIKE 'ProjectState') PS
    ON P.ProjectStateID = PS.Lookupid
LEFT JOIN (SELECT * FROM  Lookup WHERE class LIKE 'JobType') JT ON P.ProjectTypeID = JT.Lookupid
LEFT JOIN (SELECT * FROM  LinkLookup WHERE class LIKE 'JobSubType') JTS ON P.ProjectSubTypeID = JTS.LinkLookupID
LEFT JOIN Staff PM
   ON P.ProjectManagerID = PM.StaffID
LEFT JOIN (SELECT isnull(ProjectID,DocID) as [Projectid], 
                                                sum(((isnull(PriceEx, 0) * isnull(Qty, 0) * ((100 - isnull(Discperc, 0)) / 100)) )) AS [TotalEx],
                                                sum(((isnull(PriceEx, 0) * isnull(Qty, 0) * ((100 - isnull(Discperc, 0)) / 100)) * (isnull(TAX,0) / 100 + 1))) AS [TotalIncl],
                                                sum((CASE WHEN isnull(STK.IsTangible, 0) = 1 THEN isnull(qty,0) * isnull(PriceEx,0) ELSE 0 END) * ((100 - isnull(Discperc, 0)) / 100)) AS [PriceExStock], 
                                                sum((CASE WHEN isnull(STK.IsTangible, 0) = 0 THEN isnull(qty,0) * isnull(PriceEx,0) ELSE 0 END) * ((100 - isnull(Discperc, 0)) / 100)) AS [PriceExLabour],           
            sum(isnull(Qty, 0)) AS [Qty],
            sum(((isnull(PriceEx, 0) * isnull(Qty, 0) * ((isnull(Discperc, 0)) / 100)) )) AS [TotalDiscount]
            FROM  Job_Stock JS
            LEFT JOIN AccStock STK
                                                                ON JS.StockID = STK.StockID
            GROUP BY isnull(ProjectID,DocID)) JS
                ON P.ProjectID = JS.ProjectID
LEFT JOIN (SELECT jobID, max(MachineID) as [MachineID] FROM JobMachine group by jobID) JP
                ON JP.JobID = P.ProjectID
LEFT JOIN (SELECT *  FROM machineDetails) MDS
                ON Jp.MachineID = MDS.MachineConfigID
LEFT JOIN Linklookup LDT
                ON LDT.Linklookupid = JP.MachineID
LEFT JOIN Lookup GT
                ON GT.LookupID = LDT.LinkedTo
LEFT JOIN Linklookup Lo
                ON Lo.Linklookupid = MDS.LetteroppenerID
LEFT JOIN Linklookup LF
                ON LF.Linklookupid = MDS.FeederType
LEFT JOIN Linklookup LMT
                ON LMT.Linklookupid = MDS.FolderTypeID
LEFT JOIN Linklookup LB
                ON LB.Linklookupid = MDS.LabelTypeID
LEFT JOIN Linklookup LNK
                ON LNK.Linklookupid = MDS.InkCatridgeID
LEFT JOIN (SELECT * FROM MachineAddress WHERE AddressType LIKE 'Physical Address') EAC
                ON EAC.MachineID = MDS.MachineConfigID
LEFT JOIN (SELECT * FROM EntityAddress WHERE AddressType LIKE '%Delivery%') EAD
                ON EAD.EntityID = P.EntityID
LEFT JOIN (SELECT * FROM EntityAddress) EAP
                ON E.EntityID = EAP.EntityID AND EAP.EntityAddressID = (SELECT max(EntityAddressID) FROM EntityAddress WHERE EntityID = P.EntityID AND AddressType LIKE '%Postal%')

LEFT JOIN (SELECT * FROM AccDocumentSetup) DS
    ON P.DivID = DS.DivisionID
LEFT JOIN AccTaxType TT
    ON TT.TaxTypeID = E.TaxTypeID
LEFT JOIN (SELECT MAX(DocID) AS [DocID], ProjectID FROM DEBTOR_MASTER WHERE DocType = 'Sales Order' GROUP BY ProjectID)CEB 
                ON CEB.ProjectID = P.ProjectID
LEFT JOIN (SELECT DocID, left('00000000', 8- len(DocNo)) + convert(varchar,DocNo) as [Doc. No.] FROM Debtor_Master) DM2 ON DM2.DocID = CEB.DocID 

LEFT JOIN Modules PMod
	ON PMod.ModuleID = P.ModuleID
LEFT JOIN Projects MProj
	ON MProj.ProjectID = PMod.ProjectID
LEFT JOIN USers UC 
	ON UC.UserID = P.CreatedBy
LEFT JOIN USers UM 
	ON UM.UserID = P.ModifiedBy
LEFT JOIN Lookup LPP 
	ON P.ProjPriority = LPP.LookupID

WHERE P.ProjectID = @ProjectID
GROUP BY P.ProjectID, P.ProjectID, P.TicketID, P.JobCode, LPP.Value, P.ProjectName, E.Accountnum, E.Company, E.Company, E.Vatnum, EC.Contact, EC.Contact, E.compregnum,
EC.phone1, EC.Cell, EC.Email, E.fax, E.Switchboard, P.ClientPO, LD.value, P.ProjectNotes, P.CompletionNotes, PDS.StartDate, PDE.EndDate, PS.value,
JT.value, JTS.value, EA.Address1, EA.Address2, EA.Address3, EA.Region, EA.Code, EA.City, EA.Country, EAD.Address1, 
EAD.Address2, EAD.Address3, EAD.Region, EAD.Code, EAD.City, EAD.Country, EAC.Address1, EAC.Address2, EAC.Address3, EAC.Region,
EAC.Code, EAC.City, EAC.Country, [PriceExStock], EAP.Address1, EAP.Address2, EAP.Address3, EAP.Region, EAP.Code, EAP.City, EAP.Country, 
MDS.TownDie, MDS.Instalationdate, MDS.Guaranteedate, MDS.RMSDate, MDS.Serialno, MDS.CostCentre, MDS.Valuesettings, MDS.Options, 
MDS.InterfaceScale, MDS.Licenceno, lo.value, lF.value, LMT.value, LDT.value, LB.value, LNK.value, GT.value, MDS.MachineConfigID,
[PriceExLabour],  JS.Qty, JS.TotalIncl, P.QuoteAccepted, P.OrderNumber, P.FullName, P.SignOffDate, P.Designation, 
P.FNumber, P.ReleaseDate, P.ManufacturingTime, P.DateManufactured, PM.Firstname, PM.Surname, PM.Email, 
DS.CoRegNo, DS.VatRegNo, isnull(DS.ContactDetails, ''), isnull(DS.Emails, ''), isnull(DS.Telephone, ''), isnull(DS.Faxno, ''),
DS.Terms, DS.Banking, DS.Footer, DS.URL, TT.TaxTypeName, JA.Address1, JA.Address2, JA.Address3, JA.City, JA.Code, JA.Region, 
JA.Country, CEB.DocID, DM2.[Doc. No.], P.CustomerDueDate, JS.TotalEx,JS.TotalDiscount, SSales.Firstname, SSales.Surname, SSales.Email, 
SSales.BusinessEmail, SSales.BusinessEmail2 ,Pmod.ModuleName ,MProj.ProjectName  ,P.JobWeight , MDS.MachineDescription, P.DateCompleted,
ISNULL(UC.Firstname,'') + ' ' + ISNULL(UC.Surname,''), P.DateAdded, P.DateStart, P.DateEnd, ISNULL(UM.Firstname,'') + ' ' + ISNULL(UM.Surname,''), P.DateModified



GO