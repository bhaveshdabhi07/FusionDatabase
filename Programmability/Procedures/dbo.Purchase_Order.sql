SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Proc [dbo].[Purchase_Order] 
(
@DocID as  bigint
)
as 
Select * from 
(
	SELECT CD.GroupName as [Group], StockCode as [Code],LST.Value as [Type], SP.SupplierStockCode as [Supplier's Code], StockDescription as [Description] ,Comments,
	E.Company as [For Client],
	CASE WHEN P.ProjectID is not null then convert(varchar, CD.ProjectID) + ' - ' + P.ProjectName ELSE ' ' END as [Project],
	LC.Value as [Container],
	ISNULL(LGL.Value, '') as [GL Category],
	LRC.Value as [Report Category], [Qty],L.Value as [UOM],
	dbo.fnFormatNumber(PriceEx) as [Price Ex. VAT], 
	dbo.fnFormatNumber(PriceEx * (Tax / 100)) as [Unit VAT],
	dbo.fnFormatNumber(PriceEx  * (1  + Tax / 100)) as [Price Incl. VAT],
	dbo.fnFormatNumber(PriceEx * Qty) as [Total Ex. VAT],
	dbo.fnFormatNumber(Tax) as [VAT Percent],
	dbo.fnFormatNumber(PriceEx * Qty * (Tax / 100)) as [Total VAT],
  dbo.fnFormatNumber((PriceEx * Qty) - ((PriceEx * Qty * (isnull(discperc,0))/100))) AS [Total Ex. - Discount],
	dbo.fnFormatNumber(PriceEx * Qty * (1  + Tax / 100)) as [Total Incl.],
	dbo.fnFormatNumber((PriceEx * Qty * (isnull(discperc,0))/100)) as [Discount],
	isnull(BarCode,'') as [Barcode],
	isnull(SBat.BatchNumber,'') as [Batch],
	convert(varchar,CD.ETADate,103) as [ETA],
	CD.DocID
	FROM CREDITOR_DETAIL  CD
	LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
	ON CD.ProjectID = P.ProjectID
	LEFT JOIN (SELECT DocID, DateCompleted,DivisionID, EntityID FROM CREDITOR_MASTER) CM
	ON CD.DocID = CM.DocID
	LEFT JOIN (SELECT * FROM AccStockPrice) SP
	ON CD.StockID = SP.StockID AND isnull(CD.DivisionID, CM.DivisionID) = SP.DivisionID AND CM.EntityID = SP.SupplierID AND CD.PriceCategoryID = SP.PriceCategoryID AND CM.DateCompleted BETWEEN SP.ValidFrom AND SP.ValidTo
	LEFT JOIN (SELECT StockID, PurchasedBy,BarCode,DefaultBinName,JournalID,StockType From AccStock) STK
	ON CD.StockID = Stk.StockID
	LEFT JOIN Lookup LST
	ON STK.StockType = LST.LookupID
	LEFT JOIN (SELECT GLCodeID, GLCategoryID  FROM AccGLCode ) GLC
	ON - cd.StockID  = glc.GLCodeID 
	LEFT JOIN Lookup LGL
	ON isnull(GLC.GLCategoryID,STK.JournalID) = lgl.LookupID 
	LEFT JOIN Lookup L
	ON Stk.PurchasedBy = L.Lookupid
	LEFT JOIN (SELECT EntityID, AccountNum, Company from Entity  ) E
	ON CD.ClientID = E.Entityid
	LEFT JOIN Lookup LRC
	ON CD.ReportCategoryID = LRC.LookupID
	LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LC
	ON CD.ContainerID = LC.LinkLookupID
	LEFT JOIN (SELECT StockBatchID, BatchNumber FROM AccStockBatch) SBat
	ON CD.StockBatchID = SBat.StockBatchID
	WHERE CD.DocID = @DocID
) A
lEFT jOIN 

(
select * from 
(
SELECT Top 1
    ISNULL(EH.LegalName,E.Legalname) as [<legalname>],
    Case When ISNULL(DM.UseEC,0) = 0 then ISNULL(EH.Company,E.Company) ELSE EC.Contact END as [<client>],
    Case When ISNULL(DM.UseEC,0) = 0 then ISNULL(EH.Company,E.Company) ELSE EC.Contact END as [<client1>],
    ISNULL(ENC.Cell,'') AS [<scell>],
	isnull(EH.Accountnum,'') as [<holdingaccnum>],
	isnull(E.Accountnum,'') as [<companyaccnum>],
	ISNULL(E.VendorNumber,'') as [<vendornumber>],
    ISNULL(EA.Address1,'') as [<address11>],
    ISNULL(EA.Address2,'') as [<address12>],
    
    ISNULL(EA.Code,'') as [<address13>],
    CASE WHEN ISNULL(EA.Address1,'') = '' THEN (COALESCE(EAPoNo.Address1 + ', ','') + COALESCE(EAPoNo.Address2 + ', ','') + COALESCE(EAPoNo.Address3 + ', ','') + COALESCE(EAPoNo.City + ', ','') + COALESCE(EAPoNo.Code + ', ','') + COALESCE(EAPoNo.Region + '','')) ELSE (COALESCE(EA.Address1 + ', ','') + COALESCE(EA.Address2 + ', ','') + COALESCE(EA.Address3 + ', ','') + COALESCE(EA.City + ', ','') + COALESCE(EA.Code + ', ','') + COALESCE(EA.Region + '','')) END as [<postaladdress>],
	CASE WHEN ISNULL(EAPhy.Address1,'') = '' THEN (COALESCE(EAPhyNo.Address1 + ', ','') + COALESCE(EAPhyNo.Address2 + ', ','') + COALESCE(EAPhyNo.Address3 + ', ','') + COALESCE(EAPhyNo.City + ', ','') + COALESCE(EAPhyNo.Code + ', ','') + COALESCE(EAPhyNo.Region + '','')) ELSE (COALESCE(EAPhy.Address1 + ', ','') + COALESCE(EAPhy.Address2 + ', ','') + COALESCE(EAPhy.Address3 + ', ','') + COALESCE(EAPhy.City + ', ','') + COALESCE(EAPhy.Code + ', ','') + COALESCE(EAPhy.Region + '','')) END as [<physicaladdress>],
    --COALESCE(ISNULL(EA.Address1,EAPoNo.Address1) + ', ','') + COALESCE(ISNULL(EA.Address2,EAPoNo.Address2) + ', ','') + COALESCE(ISNULL(EA.Address3,EAPoNo.Address3) + ', ','') + COALESCE(ISNULL(EA.City,EAPoNo.City) + ', ','') + COALESCE(ISNULL(EA.Code,EAPoNo.Code) + ', ','') + COALESCE(ISNULL(EA.Region,EAPoNo.Region) + '','') as [<postaladdress>],
    ISNULL(ISNULL(ISNULL(ISNULL(EAPhy.Address1,EA.Address1),EAPhyNo.Address1),EAPoNo.Address1),'') as [<address1>],
    ISNULL(ISNULL(ISNULL(ISNULL(EAPhy.Address2,EA.Address2),EAPhyNo.Address2),EAPoNo.Address2),'') as [<address2>],
    ISNULL(ISNULL(ISNULL(ISNULL(EAPhy.City,EA.City),EAPhyNo.City),EAPoNo.City),'') as [<address3>],
    ISNULL(ISNULL(ISNULL(ISNULL(EAPhy.Code,EA.Code),EAPhyNo.Code),EAPoNo.Code),'') as [<address4>],
    ISNULL(ISNULL(ISNULL(ISNULL(EAPhy.Country,EA.Country),EAPhyNo.Country),EAPoNo.Country),'') as [<address5>],    
    ISNULL(EAPoNo.Address1,'') as [<poaddress1>],
    ISNULL(EAPoNo.Address2,'') as [<poaddress2>],
    ISNULL(EAPoNo.City,'') as [<poaddress3>],
    ISNULL(EAPoNo.Code,'') as [<poaddress4>],
    ISNULL(EAPoNo.Country,'') as [<poaddress5>],    
    ISNULL(E.VatNum,'') as [<cvat>],
    ISNULL(E.website,'') as [<web>],
    ISNULL(E.website,'') as [<cURL>],
    ISNULL(u.staffext,'') as [<ext>],
    ISNULL(u.staffext,'') as [<sext>],

    CASE WHEN ISNULL(EA.Address1,'') <> '' THEN ISNULL(EA.Address1,'') + Char(13) ELSE '' END +
    CASE WHEN ISNULL(EA.Address2,'') <> '' THEN ISNULL(EA.Address2,'') + Char(13) ELSE '' END +
    CASE WHEN ISNULL(EA.Address3,'') <> '' THEN ISNULL(EA.Address3,'') + Char(13) ELSE '' END +
    CASE WHEN ISNULL(EA.City,'') <> '' THEN ISNULL(EA.City,'') + Char(13) ELSE '' END +
    CASE WHEN ISNULL(EA.Country,'') <> '' THEN ISNULL(EA.Country,'') + Char(13) ELSE '' END +
    CASE WHEN ISNULL(EA.Code,'') <> '' THEN ISNULL(EA.Code,'') ELSE '' END as [<address>],
    ISNULL(u.[Consultant],'') as [<consultant>],
    ISNULL(u.staffmail,'') as[<Semail>],
    ISNULL(u.staffTel,'') as [<Stel>],
    ISNULL(u.staffFax,'') as [<Sfax>],
    ISNULL(u.staffcell,'') as [<salesrepcell>],
    ISNULL(DM.ClientPo,'') as [<refno>],
    ISNULL(DM.ClientPo,'') as [<clientorderno>],
    Case when ISNULL(DM.UseEC,0) = 0 then ISNULL(ISNULL(EH.Accountnum, EH.entityid),ISNULL(E.Accountnum, E.entityid)) ELSE ISNULL(EC.Accountnum, EC.EntitycontactID) END as [<account>],
    ISNULL(EH.VatNum,E.VatNum) as [<clientvat>],
    ISNULL(ISNULL(AttOf.AttentionOF, AEc.[AccountContact]),'') as [<contact>],
    ISNULL(ISNULL(AttOf.AttentionOF, AEc.[AccountContact]),'') as [<contact1>],
    ISNULL(ISNULL(AttOf.Email, AEc.Email),'') as [<email>],
    ISNULL(ISNULL(AttOf.Phone1, AEc.Phone1),'') as [<phone>],
    ISNULL(ISNULL(AttOf.Phone1, AEc.Phone1),'') as [<Telephone>],
    ISNULL(ISNULL(AttOf.Fax, AEc.Fax),'') as [<fax>],
    ISNULL(ISNULL(AttOf.Cell, AEc.Cell),'') as [<attCell>],
    ISNULL(ACT.TaxTypeName,'') as [<taxtype>],
    ISNULL(P.ProjectID,'') as [<projectno>],
    ISNULL(P.ProjectName,'') as [<projectname>],
    ISNULL(PCD.ProjectNum,'') as [<projectcode>],
    CONVERT(varchar,ISNULL(DM.DateCompleted, GETDATE()),103) as [<docdate>],

    CONVERT(varchar,ISNULL(DM.DeliveryDate, GETDATE()),103) as [<duedate>],
    UPPER(DM.DocType)  as [<doctype>],
    ISNULL(DS.Prefix,'') + ' '  + isnull(POP.DocPrefix,'')  + CONVERT(varchar,DM.DocNo) as [<docno>],
                  isnull(DS.ContactDetails,'')as [<companycontact>],
                isnull(DS.Emails,'')as [<companymail>],
                isnull(DS.Telephone       ,'')as [<companytel>],
                isnull(DS.Faxno,'')as [<companyfax>],
                ISNULL(DS.URL,'') AS [<URL>],
  isnull(DR.RuleName,'Standard') as [<docrule>],
          
                ISNULL(DA.Address1,'') AS [<coaddr1>],
                ISNULL(DA.Address2,'') AS [<coaddr2>],
		ISNULL(DA.Address3,'') AS [<coaddr3>],
                ISNULL(DA.Code,'') as [<coaddrcode>],
                ISNULL(DA.City,'') as [<coaddrregion>],
    DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalEx) as [<totalex>],
    DM.Currency + ' ' + dbo.fnFormatNumber((DD.TotalEx / ISNULL(DM.ROE,1))-(DD.Discount / ISNULL(DM.ROE,1))) as [<totalexcl>],
    DM.Currency + ' ' + dbo.fnFormatNumber(DD.Discount) as [<discount>],

    DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalIncl) as [<totalincl>],
    DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalIncl  - (DD.TotalEx - DD.Discount)) as [<totalvat>], 
    ISNULL(DM.Currency,'') + ' ' + dbo.fnFormatNumber((DD.TotalEx / DM.ROE) - (DD.Discount / DM.ROE)) as [<totalexdisc>],
    DS.CoRegNo as [<compreg>],
    DS.VatRegNo as [<vatno>],

    case ISNULL(DM.Delivery,0) when 0 then 'For collection' ELSE ISNULL(DM.Address,'') END as [<Daddress1>],
    ISNULL(DM.City,'') as [<Daddress2>],
    ISNULL(DM.Code,'') as [<Daddress3>],
    ISNULL(DM.region,'') as [<Daddress4>],
    ISNULL(DM.Country,'') as [<Daddress5>],
    ISNULL(LPT.Value, 'C.O.D.') as [<paymentterms>],
    ISNULL(DM.memo,'') as [<notes>],
    '' as [<terms>],
    'BANK: ' + isnull(CreditCardName,'') + char(13) + 'BRANCH: ' + isnull(BankBranchName,'') + Char(13) + 'BRANCH NO.: ' + isnull(BankBranchCode,'') + char(13) + 'ACCOUNT NO.: ' + isnull(CreditCardNumber,'') as [<banking>],
    DS.Footer as [<footer>],
    '' as [<agent>],
    DV.Division as [<division>],
    ISNULL(CONVERT(VARCHAR, DeliveryDate, 103),'') as [<deliverydate>],
    CASE WHEN isnull(DM.Delivery,0) = 1 THEN 'Deliver' ELSE 'Collect' END as [<shippingmethod>],
    E.compregnum as [<clientreg>],
    DM.Currency as [<currency>],
    ISNULL(CMP.DocType + ' ' + ISNULL(DS.Prefix,'') + ' ' + isnull(PPOP.DocPrefix,'')  + CONVERT(varchar,CMP.DocNo),'') as [<prevdocno>],
    ISNULL([ReqBy],'') as [<requestedby>],
    ISNULL([AuthBy],'') as [<authorisedby>],
    CO1.Value as [<other1>],
    CO2.Value as [<other2>],
    CO3.Value as [<other3>],    
    DM.CreditorOther4 as [<other4>],
    DM.CreditorOther5 as [<other5>],
    DM.CreditorOther6 as [<other6>],
    convert(varchar,DM.CreditorOther7,103) as [<other7>],
    convert(varchar,DM.CreditorOther8,103) as [<other8>],
    convert(varchar,DM.CreditorOther9,103) as [<other9>],
    ISNULL(ACT.TaxTypeName,'') AS [<exempt>]
    ,Isnull(ULS.FirstName,'') + ' ' + isnull(Surname,'') as [<lastmodified>]
    --DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalIncl  - (DD.TotalEx - DD.Discount)) as [<exempt>]
    ,DM.DOCID 
FROM CREDITOR_MASTER DM
LEFT JOIN (SELECT Sum(PriceEx * qty) as [TotalEx], sum(PriceEx * Qty * (isnull(discperc,0))/100) as [Discount] , sum(PriceEx * Qty * (1 - (isnull(Discperc,0) / 100)) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl], DocID    FROM CREDITOR_DETAIL    Group By DocID) DD
    ON DM.DocID = DD.DocID
LEFT JOIN (SELECT DocID, ProjectID FROM CREDITOR_DETAIL) CD on CD.DocID = DM.DocID
LEFT JOIN (SELECT ProjectID, ProjectNum FROM Projects) PCD on PCD.ProjectID = CD.ProjectID
LEFT JOIN (SELECT EntityID, Company, LegalName, VATNum, AccountNum, InvoiceTo, PaymentTerms, AlternateCompanyID, website, compregnum, VendorNumber, CreditCardName,BankBranchName,BankBranchCode,CreditCardNumber From Entity) E
    ON DM.Entityid = E.EntityID and isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT EntityID, Company, LegalName, VATNum, AccountNum, InvoiceTo, PaymentTerms From Entity) EH
    ON E.AlternateCompanyID = EH.EntityID and isnull(DM.UseEC,0) = 0
LEFT JOIN Lookup LPT 
    ON E.PaymentTerms = LPT.LookupID
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [Contact], Cell, Accountnum FROM EntityContact) EC
    ON DM.Entityid = Ec.EntityContactID and isnull(DM.UseEC,0) = 1
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [AttentionOf], Accountnum, Phone1, Fax, email, Cell FROM EntityContact) AttOf
    ON DM.AttentionOf  = AttOf.EntityContactID 
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [AccountContact], Accountnum, Phone1, Fax, email, Cell FROM EntityContact) AEC
    ON isnull(EH.InvoiceTo,E.InvoiceTo) = AEc.EntityContactID 
LEFT JOIN (SELECT ProjectID, EntityContactID, ProjectName, ProjectNum FROM Projects) P
    ON DM.ProjectID = P.ProjectID
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [ProjContact] FROM EntityContact) ECP
    ON P.EntityContactID  = ECP.EntityContactID 
LEFT JOIN ( SELECT  users.userid, isnull(users.firstname,'')+ ' ' + isnull(users.surname,'') as [Consultant] ,users.StaffID ,
            isnull(staff.Tel,'') as [StaffTel],Isnull(Staff.Fax,'') as stafffax,Isnull(staff.Email,'') as staffmail,
            isnull(staff.Cell,'') as staffcell,isnull(staff.Ext,'') as staffext 
            From users 
            Left Join Staff 
                on users.StaffID=Staff.StaffID
            ) u
    ON DM.SalesRepID = u.userid
LEFT JOIN ( SELECT * FROM AccDocumentSetup) DS
    ON DM.DivisionID = DS.DivisionID
LEFT JOIN (SELECT lookupID, Value as Division FROM Lookup) DV 
    ON DV.LookupID = DM.DivisionID
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%' AND IsDefault = 1) EA
    ON isnull(EH.EntityID,E.Entityid) = EA.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%' AND IsDefault = 1) EAPhy
    ON isnull(EH.EntityID,E.Entityid) = EAPhy.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%') EAPhyNo
    ON isnull(EH.EntityID,E.Entityid) = EAPhyNo.Entityid
    LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%') EAPoNo
    ON isnull(EH.EntityID,E.Entityid) = EAPoNo.Entityid
LEFT JOIN (SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER) CMP
    ON DM.PreviousDocID = CMP.DocID
LEFT JOIN (SELECT max(docid) as [DocID], PODocID  FROM EXPENDITURE_MASTER Group By PODocID) EM
    ON DM.DocID = EM.DocID 
LEFT JOIN (SELECT DocID,ProcessedBy, CreatedBy FROM EXPENDITURE_MASTER) iEM
    ON EM.DocID = iEM.DocID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(SurName,'') as [ReqBy], userID FROM Users) uReq
    ON iEM.CreatedBy = uReq. UserID
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(SurName,'') as [AuthBy], userID FROM Users) uAuth
    ON iEM.ProcessedBy = uAuth. UserID
LEFT JOIN AccTaxType ACT 
	ON ACT.TaxTypeID = DM.TaxTypeID
LEFT JOIN (SELECT * FROM AccPrintoutPrefix) POP
	ON DM.DocType = Pop.DocType
LEFT JOIN (SELECT * FROM AccPrintoutPrefix) PPOP
	ON CMP.DocType = PPOP.Doctype
LEFT JOIN Lookup CO1 
	ON DM.CreditorOther1 = CO1.LookupID
LEFT JOIN Lookup CO2 
	ON DM.CreditorOther2 = CO2.LookupID
LEFT JOIN Lookup CO3 
	ON DM.CreditorOther3 = CO3.LookupID
LEFT JOIN (Select EntityContactid, EntityID, Cell FROM EntityContact) ENC
    ON DM.Entityid = ENC.EntityID
    LEFT JOIN (SELECT * FROM AccDocRules) DR
                ON DM.RuleID = DR.DocRulesID
                Left Join ( SELECT * FROM DivisionAddress) DA 
                ON DM.DivisionID = DA.DivisionID 
                
   Left Join Users ULS on ULS.UserID=DM.LastModifiedBy 
WHERE DM.DocID = @DocID
)J
) T on T.DocID=A.DocID
Left Join BarcodeGen B on B.DoCNo=T.DoCID and B.DoCNo=@DocID
GO