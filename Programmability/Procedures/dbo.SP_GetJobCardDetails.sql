SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_GetJobCardDetails]
@ProjectID int 
AS

-- Created By:			Unknown
-- Date Created:		Unknown

-- Last Modified By:	Hashir
-- Last Modified Date:  20/10/2025
-- Comments			:	Added Company Cellphone and Telephone number token

Declare @StartStatusID int= CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTART_STATUS'),'-1')) 
Declare @StopStatusID int = CONVERT(INT,isnull((select top 1 SettingValue from SystemSetting where SettingName = 'TECHNICIAN_JOBSTOP_STATUS'),'-1')) 
select 
top 1 JobID,
MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END) AS JobStartDate,
MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END) AS JobStopDate,
CAST(DATEDIFF(HOUR, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END), MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END)) AS VARCHAR(10)) + ' hrs ' +
    CAST(DATEDIFF(MINUTE, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END), MAX(CASE WHEN jl.StatusID = @StopStatusID THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobDuration,
CAST(DATEDIFF(HOUR, jb.DateAdded, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END)) AS VARCHAR(10)) + ' hrs ' +
    CAST(DATEDIFF(MINUTE, jb.DateAdded, MIN(CASE WHEN jl.StatusID = @StartStatusID THEN Date END)) % 60 AS VARCHAR(10)) + ' min' AS JobResponse
into #JobDates
from JobStatus_Log jl
join Projects jb on jl.JobID=jb.ProjectID
where (jl.StatusID=@StartStatusID or jl.StatusID=@StopStatusID) and jb.isJob=1 and jb.ProjectID=@ProjectID
group by jl.JobID,jb.DateAdded

SELECT TOP 1
	getdate() AS [datetime]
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
     , convert(VARCHAR, P.ReleaseDate, 103) + ' ' + convert(VARCHAR, P.ReleaseDate, 108) AS startdate
     , convert(VARCHAR, P.DateManufactured, 103) + ' ' + convert(VARCHAR, P.DateManufactured, 108) AS enddate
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
     ,ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') AS companySalesCons
     ,ISNULL(s.Email,'') AS companySalesConsPersonalEmail
     ,ISNULL(s.BusinessEmail,'') AS companySalesConsBusinessEmail
     ,ISNULL(s.BusinessEmail2,'') AS companySalesConsBusinessEmail2
	 ,DBO.GetEntityDivisions(E.EntityID) AS Divisions
     ,DBO.GetEntityGroup(E.EntityID) AS Groups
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
	 ,'' as Signature, -- For Setting Signature on server method
/*{signature}*/
IIF(jd.JobStartDate IS NULL,'',FORMAT(jd.JobStartDate, 'dd/MM/yyyy hh:mm tt')) AS JobStartDate,
IIF(jd.JobStopDate IS NULL,'',FORMAT(jd.JobStopDate, 'dd/MM/yyyy hh:mm tt')) AS JobStopDate,
jd.JobDuration,
jd.JobResponse,
E.comptel as Cell
FROM Projects P
LEFT JOIN (SELECT EntityID, Company, VatNum, Switchboard, Fax, AccountNum, TaxTypeID, SalesConsID, compregnum,comptel FROM  Entity) E
	ON P.Entityid = E.Entityid
LEFT JOIN (SELECT StaffID,Firstname,Surname,Email,BusinessEmail,BusinessEmail2 FROM Staff) S 
	ON S.StaffID = E.SalesConsID
LEFT JOIN JobAddress JA
    ON JA.ProjectID = P.ProjectID
		AND JA.isJobtLocation = 1
LEFT JOIN (SELECT LookupID, Class,Value FROM Lookup) LD
    ON P.DivID = LD.Lookupid
		AND LD.class = 'divisions'
LEFT JOIN EntityAddress EA
    ON E.EntityID = EA.EntityID 
		AND isnull(EA.IsDefault, 0) = 1
LEFT JOIN (SELECT ProjectID, min(ProjDate) AS [StartDate] FROM ProjectDates  WHERE isnull(IsStartEndDate, 0) = 1 AND ProjectID = @ProjectID GROUP BY ProjectID) PDS
    ON P.ProjectID = PDS.ProjectID
LEFT JOIN (SELECT ProjectID, max(ProjDate) AS [EndDate] FROM ProjectDates WHERE isnull(IsStartEndDate, 0) = 1 AND ProjectID = @ProjectID GROUP BY ProjectID) PDE
    ON P.ProjectID = PDE.ProjectID
LEFT JOIN (SELECT min(EntityContactID) as EntityContactID, ProjectID FROM ProjContacts WHERE ProjectID = @ProjectID GROUP BY ProjectID) PC
    ON PC.ProjectID = P.ProjectID
LEFT JOIN (SELECT EntityContactID, isnull(Firstname, '') + ' ' + isnull(Surname, '') AS [Contact], Phone1, fax, Cell, Email FROM EntityContact) EC
    ON PC.EntitycontactID = EC.Entitycontactid
LEFT JOIN (SELECT LookupID, Class,Value FROM Lookup) PS
    ON P.ProjectStateID = PS.Lookupid
		AND PS.Class = 'ProjectState'
LEFT JOIN (SELECT LookupID, Class,Value FROM Lookup) JT 
	ON P.ProjectTypeID = JT.Lookupid
		AND JT.class = 'JobType'
LEFT JOIN (SELECT LinkLookupID, Class,Value FROM LinkLookup) JTS 
	ON P.ProjectSubTypeID = JTS.LinkLookupID
		 AND JTS.class = 'JobSubType'
LEFT JOIN (SELECT StaffID, Firstname, Surname, Email FROM Staff) PM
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
LEFT JOIN (SELECT jobID, max(MachineID) as [MachineID] FROM JobMachine WHERE JobID = @ProjectID group by jobID) JP
	ON JP.JobID = P.ProjectID
LEFT JOIN machineDetails MDS
	ON Jp.MachineID = MDS.MachineConfigID
LEFT JOIN (SELECT LinkLookupID, Value, LinkedTo FROM LinkLookup) LDT
	ON LDT.Linklookupid = JP.MachineID
LEFT JOIN (SELECT LookupID, Value FROM Lookup) GT
	ON GT.LookupID = LDT.LinkedTo
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) Lo
	ON Lo.Linklookupid = MDS.LetteroppenerID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LF
	ON LF.Linklookupid = MDS.FeederType
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LMT
	ON LMT.Linklookupid = MDS.FolderTypeID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LB 
	ON LB.Linklookupid = MDS.LabelTypeID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LNK
	ON LNK.Linklookupid = MDS.InkCatridgeID
LEFT JOIN MachineAddress EAC
	ON EAC.MachineID = MDS.MachineConfigID
		AND EAC.AddressType = 'Physical Address'
LEFT JOIN EntityAddress EAD
	ON EAD.EntityID = P.EntityID
		AND EAD.AddressType LIKE '%Delivery%'
LEFT JOIN (SELECT max(EntityAddressID) AS ID,EntityID FROM EntityAddress WHERE AddressType LIKE '%Postal%' GROUP BY EntityID) EAPM
	ON EAPM.EntityID = P.EntityID
LEFT JOIN EntityAddress EAP
	ON EAP.EntityAddressID = EAPM.ID
LEFT JOIN AccDocumentSetup DS
    ON P.DivID = DS.DivisionID
LEFT JOIN (SELECT TAxTypeID, TaxTypeName FROM AccTaxType) TT
    ON TT.TaxTypeID = E.TaxTypeID
LEFT JOIN (SELECT MAX(DocID) AS [DocID], ProjectID FROM DEBTOR_MASTER WHERE DocType = 'Sales Order' AND ProjectID = @ProjectID GROUP BY ProjectID)CEB 
	ON CEB.ProjectID = P.ProjectID
LEFT JOIN (SELECT DocID, left('00000000', 8- len(DocNo)) + convert(varchar,DocNo) as [Doc. No.] FROM Debtor_Master) DM2 
	ON DM2.DocID = CEB.DocID 
LEFT JOIN Modules PMod
	ON PMod.ModuleID = P.ModuleID
LEFT JOIN Projects MProj
	ON MProj.ProjectID = PMod.ProjectID
LEFT JOIN (SELECT userID, Firstname, Surname FROM USers) UC 
	ON UC.UserID = P.CreatedBy
LEFT JOIN (SELECT userID, Firstname, Surname FROM USers) UM 
	ON UM.UserID = P.ModifiedBy
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LPP 
	ON P.ProjPriority = LPP.LookupID
left join #JobDates JD 
	ON P.ProjectID=JD.JobID
WHERE P.ProjectID = @ProjectID
GO