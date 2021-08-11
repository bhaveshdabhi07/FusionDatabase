SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SPStatements] --exec SPStatements 11055,1,'R','20170508'
(
@Entityid as integer,
@DivID as integer,
@Currency as varchar(50),
@date as Datetime
)
AS

DECLARE @IsSupplier as bit
DECLARE @Period as integer
DECLARE @UseEC as integer
SET @Entityid =@Entityid--{entityid}
SET @UseEC = 0
SET @DivID = @DivID--{divisionid}
set @date = @date--'{date}'
set @Period = 99999999 --{period}
set @Currency = @Currency --'{currency}'


select 

*

from
(
SELECT DS.CoRegNo as [<compreg>],
DS.VatRegNo as [<vatno>],
isnull(DS.Telephone     ,'')as [<companytel>],
isnull(DS.ContactDetails,'')as [<companycontact>],
  isnull(DS.Faxno,'')as [<companyfax>],
ISNULL(DA.Address1,'') AS [<coaddr1>],
ISNULL(DA.Address2,'') AS [<coaddr2>],
ISNULL(DA.Address3,'') AS [<coaddr3>],
ISNULL(DA.Code,'') as [<coaddrcode>],
ISNULL(DA.City,'') as [<coaddrregion>],
CASE WHEN ISNULL(E.IsSupplier,0) = 0 THEN 'Debtor Statement' ELSE 'Creditor Statement' END as [<doctype>],
@Date as [<docdate>],
Case WHEN @UseEC= 0 then E.Company ELSE EC.Client END as [<client>],
Case WHEN @UseEC= 0 then E.Legalname ELSE EC.Client END as [<legalname>],
Case WHEN @UseEC= 0 then ECT.ATT ELSE EC.Client END as [<contact>],
Case WHEN @UseEC= 0 THEN EA.Address1 ELSE ECA.Address1 END as [<address1>],
Case WHEN @UseEC= 0 THEN EA.Address2 ELSE ECA.Address2 END as [<address2>],
Case WHEN @UseEC= 0 THEN EA.Code ELSE ECA.Code END as [<address3>],
Case WHEN @UseEC= 0 THEN EA.city ELSE ECA.city END as [<address4>],
Case WHEN @UseEC= 0 THEN E.AccountNo ELSE EC.AccountNo END as [<account>],
Case WHEN @UseEC= 0 THEN E.VatNum ELSE '' END as [<clientvat>],
Case WHEN @UseEC= 0 THEN E.VatNum ELSE '' END as [<cvat>],
CASE WHEN @UseEC= 0 THEN E.Switchboard ELSE EC.Phone1 END as [<phone>],
CASE WHEN @UseEC= 0 THEN ISNULL(E.Email,'')  ELSE ISNULL(EC.Email,'')  END as [<email>],
E.Fax as [<fax>],
ECT.Cell as [<cell>],
ISNULL(E.compregnum,'') AS [<clientreg>],
ltrim(rtrim(Replace(Replace(isnull(replace(EA.Address1,char(13),'') + char(13),'')
+ isnull(replace(EA.Address2,char(13),'') +  char(13),'')
+ isnull(replace(EA.Address3,char(13),'') + char(13),'')
+ isnull(replace(EA.Code,char(13),'') + char(13),'')
+ isnull(replace(EA.city,char(13),'') + char(13),'')
+ isnull(replace(EA.country,char(13),''),''), char(13) + char(13), Char(13)), char(13) + char(13), Char(13)))) as [<address>],
DS.Terms as [<terms>],
DS.Banking as [<banking>],
DS.Footer as [<footer>],
E.RefNo as [<clientorderno>],
'{totalincl}' as [<totalincl>],
'{120days}' as [<120days>],
'{90days}' as [<90days>],
'{60days}' as [<60days>],
'{30days}' as [<30days>],
'{current}' as [<current>],
ld.value as [<division>]
,E.EntityID
,DS.ProductImage as [Logo]
FROM AccDocumentSetup DS
LEFT JOIN (SELECT Company,Legalname, InvoiceTo, Entityid, VatNum,Isnull(Accountnum,Entityid) as [AccountNo], Switchboard, fax, compregnum,Email, IsSupplier, RefNo from Entity ) E
ON E.Entityid = @Entityid AND @UseEC = 0
LEFT JOIN (SELECT EntityContactID, isnull(firstname, '') + ' ' + isnull(surname,'') as [ATT],Cell FROM EntityContact) ECT
ON  @UseEC = 0 AND ECT.EntityContactID = E.InvoiceTo
LEFT JOIN (SELECT EntityContactID, isnull(firstname, '') + ' ' + isnull(surname,'') as [client], Phone1 ,PostalAddrID, isnull(Accountnum, Entitycontactid) as [AccountNo],Email FROM EntityContact) EC
ON @Entityid = EC.Entitycontactid AND @UseEC = 1
LEFT JOIN (SELECT  top 1 * FROM EntityAddress where Addresstype like '%postal%' and Entityid = @Entityid) EA
ON EA.Entityid = @Entityid 
LEFT JOIN (SELECT * FROM EntityAddress) ECA
ON EC.PostalAddrID = ECA.Entityaddressid
LEFT JOIN Lookup ld on ld.LookupID = DS.DivisionID
LEFT JOIN (SELECT Min(EntityDivisionID) as [EntityDivisionID], EntityID FROM EntityDivision Group BY EntityID) ED
ON E.EntityID = ED.EntityID
LEFT JOIN (SELECT * FROM EntityDivision) ED2
ON ED.EntityDivisionID = ED2.EntityDivisionID 
Left Join ( SELECT * FROM DivisionAddress) DA 
ON E.EntityID = DA.DivisionID 
WHERE
(DS.divisionID = @DivID )
OR
(@DivID = 0 AND DS.DivisionID = ED2.DivisionID)
) P
Left join 
(

select * from

(
--opening balances
SELECT convert(varchar,DateCreated,111) as [Date], 'Opening Balance' as  [Invoice No.], /*null as [Job], */
dbo.fnFormatNumber(-1 * (isnull(AmtCurrent,0) + isnull(Amt30,0) +isnull(Amt60,0) +isnull(Amt90,0) +isnull(Amt120,0)))  as [Total Invoiced],
dbo.fnFormatNumber(isnull(paid,0)) as [Paid],
dbo.fnFormatNumber(isnull([CrdAllocated],0) + isnull([TrnAllocated],0)) as [Credited],
dbo.fnFormatNumber(-1 * (isnull(AmtCurrent,0) + isnull(Amt30,0) +isnull(Amt60,0) +isnull(Amt90,0) +isnull(Amt120,0))- isnull(Paid,0) - isnull([CrdAllocated],0) - isnull([TrnAllocated],0))  as [Outstanding],
'' as [Project], NULL as ClientPO
,OB.EntityID ,'' as Descr
FROM ACCOPENINGBALANCE  OB
LEFT JOIN (SELECT sum(isnull(PaymentPortion,0)) as [Paid] ,InvoiceDocID, M.Entityid FROM DEBTOR_MASTER M 
       LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID FROM DEBTOR_PAYMENT) P
       ON M.DocID  = P.PaymentDocID
       WHERE DocType = 'Payment Receipt'  AND DateCompleted < @Date
       GROUP By InvoiceDocID,M.Entityid) DP
ON OB.EntityID = DP.EntityID AND DP.InvoiceDocID = -1
LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) EH
ON OB.EntityID = EH.EntityID
LEFT JOIN (SELECT sum(isnull(PaymentPortion,0))  as [CrdAllocated] ,InvoiceDocID, Entityid FROM DEBTOR_MASTER M 
        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID FROM DEBTOR_PAYMENT WHERE InvoiceDocID = -1) P
        ON M.DocID  = P.PaymentDocID
       WHERE DocType = 'Credit Note'  AND InvoiceDocID is not null AND DateCompleted < @Date  AND M.Period <= @Period AND isnull(M.PreviousDocID,0) = 0
       GROUP By InvoiceDocID, M.ROE, Entityid) CrdDP
ON OB.EntityID = CrdDP.Entityid AND  CrdDP.InvoiceDocId = -1
LEFT JOIN (SELECT sum(isnull(Credit,0) - isnull(Debit,0)) as [TrnAllocated], InvoiceDocID, EntityID FROM LEDGER_ADJUST_DETAIL LAD 
WHERE isnull(LAD.InvoiceDocID, 0) <> 0 
AND IsFromAccount = 1 GROUP BY LAD.InvoiceDocID,EntityID ) LAD
ON OB.EntityID = LAD.EntityID AND LAD.InvoiceDocID = -1
WHERE  ((-1 * (isnull(AmtCurrent,0) + isnull(Amt30,0) +isnull(Amt60,0) +isnull(Amt90,0) +isnull(Amt120,0))- isnull(Paid,0) - isnull([CrdAllocated],0)) <> 0) 
AND (OB.Entityid = @EntityID OR EH.AlternateCompanyID = @EntityID)
AND OB.Currency = @Currency
AND (OB.Divisionid = @DivID OR @DivID = 0)

union all

--Unallocated Inter-Account Transfers
SELECT Convert(Varchar,LAD.AdjustDate,111), 
CASE WHEN isnull(LAM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(LAM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END, 
dbo.fnFormatNumber(0) as [Total Invoiced], dbo.fnFormatNumber(0) as [Paid], 
dbo.fnFormatNumber((isnull(Credit,0) - isnull(Debit,0)) / isnull(LAM.ROE,1)) as [Credited], 
    dbo.fnFormatNumber(( -1 * (isnull(Credit,0) - isnull(Debit,0))) / isnull(LAM.ROE,1)) as [Total],
null as [Project], NULL as ClientPO, E.EntityID,'' as Descr
FROM LEDGER_ADJUST_MASTER LAM
LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
ON LAM.DocID= LAD.DocID
LEFT JOIN (SELECT EntityID, Company, IsSupplier, EntityCategoryID, SalesConsID, AlternateCompanyID FROM Entity) E
ON LAD.EntityID = E.EntityID
WHERE (LAD.Entityid = @EntityID OR E.AlternateCompanyID =@EntityID )
AND isnull(LAM.IsComplete,0) = 1
AND LAD.AdjustDate < @Date
and (LAD.divisionid = @DivID OR @DivID = 0)
AND LAM.Currency = @Currency
AND isnull(LAD.InvoiceDocID,0) = 0
and isnull((SELECT top 1 AccPeriodID FROM ACCAccountingPeriod where LAD.AdjustDate between StartDate and EndDate),0) <= @Period


UNION ALL         

--Unallocated credit notes
SELECT convert(varchar,DateCompleted,111),  isnull(DS.Prefix,'') + ' ' + convert(varchar, DM.DocNO) + ' Unallocated Credit Note',/*null as [Job],*/ 
dbo.fnFormatNumber(0),dbo.fnFormatNumber(0), 
dbo.fnFormatNumber((DD.Credit  / isnull(DM.ROE,1)  - isnull(allocated,0))), 
dbo.fnFormatNumber( -1 * ((DD.Credit / isnull(DM.ROE,1)   - isnull(allocated,0)))),
convert(varchar,P.ProjectID) + ': ' + P.ProjectName as [Project],DM.ClientPO, DM.EntityID,DM.Descr 
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) )  as [Credit], DocID FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 group by docid) DD
ON DM.DocID=DD.DocID 
LEFT JOIN (SELECT DocID, ROE FROM DEBTOR_MASTER) DM2 
ON Dm.PreviousDocID = DM2.DocID
LEFT JOIN (SELECT PaymentDocID, sum(PaymentPortion) as [Allocated]  FROM DEBTOR_PAYMENT Group by PaymentDocID) DP
ON DM.DocID = DP.PaymentDocID
LEFT JOIN (SELECT DivisionID, Prefix from AccDocumentSetup ) DS 
ON DM.DivisionID = DS.DivisionID
LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
ON DM.ProjectID = P.ProjectID
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE  (Dm.Entityid = @EntityID OR E.AlternateCompanyID = @EntityID)
AND isnull(DM.UseEC,0) = @UseEc
AND DM.DocType = 'Credit Note'
AND DM.DocStatus = 'Completed'
AND DM.DateCompleted < @Date
AND DM2.Docid is  null
and (dm.divisionid = @DivID  OR @DivID = 0)
AND DM.Currency = @Currency
AND ( -1 * ((DD.Credit / isnull(DM.ROE,1)   - isnull(allocated,0)))) <>0
and DM.Period <= @Period
AND DM.DateCompleted > isnull(AOB.DateCreated, '1800/01/01')
AND abs(round((DD.Credit  / isnull(DM.ROE,1)  - isnull(allocated,0)),2)) <> 0 

Union All

--Unallocated Payments
SELECT convert(varchar,DateCompleted,111), isnull(DS.Prefix,'') + ' ' + convert(varchar, DM.DocNO) +  ' Unallocated Payment',/*null as [Job],*/ '0.00', 
dbo.fnFormatNumber(DP.PaymentPortion / isnull(DM.ROE,1)), 
dbo.fnFormatNumber(0), 
dbo.fnFormatNumber( -1 * DP.PaymentPortion  / isnull(DM.ROE,1)),
'' as [Project],DM.ClientPO, DM.EntityID,Dm.Descr
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM DEBTOR_PAYMENT ) DP
ON DM.DocID = DP.PaymentDocID and InvoiceDocID  = -2
LEFT JOIN (SELECT DivisionID, Prefix from AccDocumentSetup ) DS 
ON DM.DivisionID = DS.DivisionID
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE DocType in ('Payment Receipt')  AND DocStatus = 'Completed' AND DateCompleted < @Date 
and (Dm.Entityid =  @EntityID OR E.AlternateCompanyID =@EntityID )
AND isnull(DM.UseEC,0) = @UseEc
AND isnull(IsNotAllocated,0) = 1
and (dm.divisionid = @DivID  OR @DivID = 0)
AND DM.Currency = @Currency
and DM.Period <= @Period
AND DM.DateCompleted > isnull(AOB.DateCreated, '1800/01/01')


union all


SELECT convert(varchar,datecompleted,111) as [Date], isnull(DS.Prefix,'') + ' ' +  convert(varchar,DM.DocNo)  as [Invoice No.],/*Job, */
dbo.fnFormatNumber(isnull(totalincl,0)  / isnull(DM.ROE,1)) as [Total Invoiced],
dbo.fnFormatNumber(isnull(DP.Paid,0)) as [Paid],
dbo.fnFormatNumber(isnull(TotalCredit,0) + isnull(CrdAllocated,0) + isnull(DP.[Discounted],0) + isnull(LAD.TRnAllocated,0)) as [Credited],
dbo.fnFormatNumber(round(cast((isnull(totalincl,0)  / isnull(DM.ROE,1)) - (isnull(DP.Paid,0)) - (isnull(TotalCredit,0) + isnull(CrdAllocated,0)  + isnull(LAD.TRnAllocated,0) + isnull(DP.[Discounted],0)) as decimal(18,8)),2)) as [Outstanding],
convert(varchar,P.ProjectID) + ': ' + P.ProjectName as [Project],DM.ClientPO, DM.EntityID,DM.Descr
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 group by docid) DD
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT EntityID, AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT sum(isnull(PaymentPortion,0)) as [Paid],sum(isnull(SettlementDiscount,0)) as [Discounted] ,InvoiceDocID FROM DEBTOR_MASTER M 
        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID,SettlementDiscount FROM DEBTOR_PAYMENT) P
        ON M.DocID  = P.PaymentDocID
       WHERE DocType = 'Payment Receipt' AND InvoiceDocID is not null  --AND DateCompleted < @Date  AND M.Period <= @Period
       GROUP By InvoiceDocID) DP
ON Dm.DocID = DP.InvoiceDocId 
LEFT JOIN (SELECT PreviousDocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(D.Tax,0) /100 + 1) ) / isnull(M.ROE,1) as [TotalCredit] FROM DEBTOR_MASTER M
  LEFT JOIN (SELECT DocID, PriceEx, Qty,DiscPerc, Tax,HandlingFeePerc FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0) D
ON M.DocID = D.DocID
WHERE DocType = 'Credit Note'  AND DocStatus = 'Completed' AND M.Period <= @Period AND DateCompleted < @Date 
Group by PreviousDocID, M.ROE) DM2
ON Dm.DocID = DM2.PreviousDocID
LEFT JOIN (SELECT sum(isnull(PaymentPortion,0))  as [CrdAllocated] ,InvoiceDocID FROM DEBTOR_MASTER M 
        LEFT JOIN (SELECT PaymentPortion, InvoiceDocID, PaymentDocID FROM DEBTOR_PAYMENT) P
        ON M.DocID  = P.PaymentDocID
       WHERE DocType = 'Credit Note'  AND InvoiceDocID is not null AND DateCompleted < @Date  AND M.Period <= @Period AND isnull(M.PreviousDocID,0) = 0
       GROUP By InvoiceDocID, M.ROE) CrdDP
ON Dm.DocID = CrdDP.InvoiceDocId
LEFT JOIN (SELECT sum(isnull(Credit,0) - isnull(Debit,0)) as [TrnAllocated], InvoiceDocID, Entityid FROM LEDGER_ADJUST_DETAIL LAD 
WHERE isnull(LAD.InvoiceDocID, 0) <> 0 
AND IsFromAccount = 1 GROUP BY LAD.InvoiceDocID,Entityid ) LAD
ON DM.DocID = LAD.InvoiceDocID AND DM.EntityID = LAD.Entityid
LEFT JOIN (SELECT ProjectID, ProjectName  From Projects) P
ON DM.ProjectID = P.ProjectID
LEFT JOIN (SELECT DivisionID, Prefix from AccDocumentSetup ) DS 
ON DM.DivisionID = DS.DivisionID
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE DocType in ('Invoice') AND DocStatus = 'Completed' AND DateCompleted < @Date 
and (Dm.Entityid =  @EntityID OR E.AlternateCompanyID = @EntityID )
AND isnull(DM.UseEC,0) = @UseEc
AND (((isnull(DD.TotalIncl,0))   / isnull(DM.ROE,1) ) - (isnull(DP.Paid,0)) - isnull(CrdAllocated,0) -(isnull(TotalCredit,0))) <> 0.00
and (dm.divisionid = @DivID  OR @DivID = 0)
AND DM.Currency = @Currency
AND DM.Period <= @Period
AND DM.DateCompleted > isnull(AOB.DateCreated, '1800/01/01')
AND round(cast((isnull(totalincl,0)  / isnull(DM.ROE,1)) - (isnull(DP.Paid,0)) - (isnull(TotalCredit,0) + isnull(CrdAllocated,0) + isnull(DP.[Discounted],0)) as decimal),2) <> 0
) A
--ORDER BY [Date]

)z on Z.entityID =P.entityID 
left join(
select
*
From
(

SELECT B.Entityid + '#' + ISNULL(Currency, 'R') as EID,Account,Company as [Client],[AccContact] as [Contact],E.Switchboard as [Phone], E.Email,ll.value as [Account Status], Currency, 
     convert(varchar,cast(Sum(isnull([Current],0)) as money),1) as [Current], 
     convert(varchar,cast(sum(isnull([30days],0)) as money),1) as [30 Days], 
     convert(varchar,cast(Sum(isnull([60days],0)) as money),1) as [60 Days], 
     convert(varchar,cast(sum(isnull([90days],0)) as money),1) as [90 Days], 
     convert(varchar,cast(sum(isnull([120days],0)) as money),1) as [120+ Days], 
     convert(varchar,cast(Sum(isnull([Current],0)) + sum(isnull([30days],0)) + Sum(isnull([60days],0)) + sum(isnull([90days],0)) + sum(isnull([120days],0)) as money),1) as [Outstanding Balance]
, dbo.[fnRemoveNonNumericCharacters](B.Entityid) as Entityid
FROM (
SELECT Entityid, DivisionID, Currency,EntityCategoryID,SalesConsID, 
CAST(cast(Case When DateCompleted >= dateadd(d,-30,@Date)  then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [Current],
CAST(cast(Case When DateCompleted Between dateadd(d,-60,@Date) And dateadd(d,-30,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [30Days], 
CAST(cast(Case When DateCompleted Between dateadd(d,-90,@Date) And dateadd(d,-60,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2))  as [60Days], 
CAST(cast(Case When DateCompleted Between dateadd(d,-120,@Date) And dateadd(d,-90,@Date) then Totalincl End as DECIMAL(20,8)) as decimal(20,2)) as [90Days],
CAST(cast(Case When DateCompleted < dateadd(d,-120,@Date) then Totalincl  End as DECIMAL(20,8)) as decimal(20,2)) as [120Days]
FROM (
--Invoices
SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(EH.EntityID,DM.Entityid)) As [EntityID] , 
Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], TotalIncl / isnull(DM.ROE,1) as [TotalIncl], 
DateCompleted,DivisionID,ROE,Currency,
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID], isnull(EH.SalesConsID,E.SalesConsID) as [SalesConsID]

FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID, cast(Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as decimal(20,8)) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by docid) DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID, AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum, Company         ,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE DocType in ('Invoice','Supplier Invoice') And DocStatus = 'Completed' 
AND DM.DateCompleted <@Date 
AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')
            
UNION ALL

--Inter-Account Transfers
SELECT LAM.DocID, CASE WHEN isnull(LAM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(LAM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END as [Doc. Type],
'EN' + Convert(varchar,isnull(EH.EntityID,LAD.EntityID)),
isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) as [Account], isnull(EH.Company,E.Company),
(isnull(Debit,0) - isnull(Credit,0)) / isnull(LAM.ROE,1),isnull(DM.DateCompleted,LAD.AdjustDate), LAD.DivisionID,isnull(LAM.ROE,1) as [ROE], 
isnull(LAM.Currency,'') as [Currency],
isnull(EH.EntityCategoryID,E.EntityCategoryID),isnull(EH.SalesConsID,E.SalesConsID)

FROM LEDGER_ADJUST_MASTER LAM
LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
ON LAM.DocID= LAD.DocID
LEFT JOIN (SELECT EntityID,AccountNum, Company, IsSupplier, EntityCategoryID, SalesConsID,AlternateCompanyID FROM Entity) E
ON LAD.EntityID = E.EntityID
LEFT JOIN (SELECT EntityID,AccountNum, Company, IsSupplier, EntityCategoryID, SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID
LEFT JOIN (SELECT DocID, DateCompleted FROM DEBTOR_MASTER) DM
ON LAD.InvoiceDocID = DM.DocID
WHERE isnull(LAD.EntityID,0) <> 0
AND isnull(E.IsSupplier,0)  = 0
AND isnull(LAM.IsComplete,0) = 1
AND LAD.AdjustDate <@Date 

Union all
        
--Allocated Credit Notes
SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
(-1) *  (TotalIncl / isnull(DM.ROE,1)) as [TotalIncl], 
Case WHEN PrevCompleted is null then DM.DateCompleted Else PrevCompleted END as [DateCompleted],DivisionID,
DM.ROE,DM.Currency, 
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],isnull(EH.SalesConsID,E.SalesConsID)

FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 group by docid) DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted] FROM DEBTOR_MASTER ) DM2
ON DM.PreviousDocid = Dm2.DocID
LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE DocType in ('Credit Note', 'Supplier Credit Note') And DocStatus = 'Completed' and isnull(DM.Previousdocid,0) <> 0
And DM.DateCompleted <@date 
AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')

UNION ALL 

--Un-Allocated Credit Notes
SELECT DM.DocID, DM.DocType, Case when isnull(DM.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
(-1) * (TotalIncl / isnull(DM.ROE,1)) as [TotalIncl],
Case WHEN PrevCompleted is null then DM.DateCompleted Else PrevCompleted END as [DateCompleted],DivisionID,
DM.ROE,DM.Currency,
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID], isnull(EH.SalesConsID,E.SalesConsID)

FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID,Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl] FROM DEBTOR_DETAIL where isnull(ComponentOfLineID,0) = 0 group by docid) DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted] FROM DEBTOR_MASTER ) DM2
ON DM.PreviousDocid = Dm2.DocID
LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
LEFT JOIN (SELECT PaymentDocID, sum(PaymentPortion) as [Allocated] FROM DEBTOR_PAYMENT group by PaymentDocID) DP
ON DM.DocID = DP.PaymentDocID 
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM.Entityid = AOB.EntityID AND isnull(DM.UseEC,0) = isnull(AOB.UseEC,0) AND DM.DivisionID = AOB.DivID
WHERE DocType in ('Credit Note','Supplier Credit Note') And DocStatus = 'Completed' and isnull(DM.Previousdocid,0) = 0
and DM.DateCompleted < @Date  
AND DM.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01')        

Union all

--Payments
SELECT DM.PaymentDocID, 'Payment Receipt', Case when isnull(DM3.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
(-1) * (isnull(PaymentPortion,0) + isnull(SettlementDiscount,0) /*/ isnull(DM3.ROE,1)*/ ) as [TotalIncl], 
Case WHEN PrevCompleted is null then DM3.DateCompleted Else PrevCompleted END as [DateCompleted], DM3.DivisionID,
DM3.ROE,DM3.Currency,
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
isnull(EH.SalesConsID,E.SalesConsID)
FROM DEBTOR_PAYMENT DM
LEFT JOIN (SELECT DocID, DateCompleted as [PrevCompleted],DivisionID FROM DEBTOR_MASTER ) DM2
ON DM.InvoiceDocID = Dm2.DocID
LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
ON DM.PaymentDocID = DM3.DocID
LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
ON DM3.EntityID = E.EntityID AND isnull(DM3.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM3.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM3.EntityID = EC.EntityContactID AND isnull(DM3.UseEC,0) = 1
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM3.Entityid = AOB.EntityID AND isnull(DM3.UseEC,0) = isnull(AOB.UseEC,0) AND DM3.DivisionID = AOB.DivID
where InvoiceDocID <> -1 and dm3.doctype in ('Payment Receipt', 'Supplier Payment')
and dm3.datecompleted < @date  
AND DM3.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01') 

Union all


-- 120 Day OB Payments
SELECT  OB.EntityID, 'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID)  as [Account],E.Company,
-CASE when isnull(-1 * Amt120,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt120,0) 
ELSE       
CASE WHEN isnull(-1 * Amt120,0) > isnull(Paid,0) AND isnull(Paid,0) > 0 THEN isnull(Paid,0) END
END as [TotalIncl],
dateadd(d,-120,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID

FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date   AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-120,datecreated) < @Date

UNION ALL

-- 90 Day OB Payments
SELECT  OB.EntityID, 'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt90,0) 
ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0)  > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0) END
END as [TotalIncl],
dateadd(d,-90,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-90,datecreated) < @Date

UNION ALL

-- 60 Day OB Payments
SELECT  OB.EntityID, 'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt60,0) 
ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) END
END as [TotalIncl],
dateadd(d,-60,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-60,datecreated) < @Date

UNION ALL

-- 30 Day OB Payments
SELECT  OB.EntityID, 'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) <= isnull(Paid,0) THEN  isnull(-1 * Amt30,0) 
ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) END
END as [TotalIncl],
dateadd(d,-30,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date  AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-30,datecreated) < @Date

UNION ALL

-- Current OB Payments
SELECT  OB.EntityID,'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
-CASE when isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) <= isnull(Paid,0) THEN  isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0)
ELSE CASE WHEN isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0) + isnull(-1 * Amt30,0) + isnull(-1 * AmtCurrent,0) > isnull(Paid,0) AND isnull(Paid,0) > isnull(-1 * Amt120,0) + isnull(-1 * Amt90,0) + isnull(-1 * Amt60,0)  + isnull(-1 * Amt30,0) THEN isnull(Paid,0) - isnull(-1 * Amt120,0)  - isnull(-1 * Amt90,0) - isnull(-1 * Amt60,0) - isnull(-1 * Amt30,0) END
END as [TotalIncl],
dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid] FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType = 'Payment Receipt' AND isnull(PaymentPortion,0) > 0 Group by Entityid) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) > 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date

UNION ALL

-- Negative OB Payments
SELECT  PaymentDocID, 'Opening Balance',
'EN' + CONVERT(Varchar,isnull(E.AlternateCompanyID,OB.EntityID)) as [ID],isnull(E.AccountNum,E.EntityID) as [Account],E.Company,
- isnull(Paid,0) as [TotalIncl],
dateadd(d,-0,datecreated) as [DateCompleted], OB.DivisionID , OB.ROE, OB.Currency,E.EntityCategoryID,E.SalesconsID
FROM AccOPENINGBALANCE OB
LEFT JOIN (SELECT EntityID, SUM(PaymentPortion) as [Paid], DPi.PaymentDocID FROM DEBTOR_PAYMENT DPi
LEFT JOIN (SELECT DocID, DateCompleted, Period, DocType FROM DEBTOR_MASTER) DMi
ON DPi.PaymentDocID = DMi.DocID
where InvoiceDocID = -1 AND DMi.DateCompleted < @Date AND DMi.DocType = 'Payment Receipt'  Group by Entityid, DPi.PaymentDocID) DP
ON OB.Entityid = DP.EntityID
LEFT JOIN (SELECT EntityID, Company, Accountnum, IsSupplier,EntityCategoryID,SalesconsID,AlternateCompanyID  FROM Entity) E
ON OB.Entityid  = E.EntityID
WHERE isnull(Paid,0) < 0 AND ISNULL(E.IsSupplier,0) = @IsSupplier AND dateadd(d,-0,datecreated) < @Date

UNION ALL

--OB Settlement discounts
SELECT DM.PaymentDocID, 'OB Settlement Discount', Case when isnull(DM3.UseEC,0) = 0 THEN 'EN' ELSE 'EC' END + convert(varchar,isnull(E.AlternateCompanyID,DM.Entityid)) As [EntityID] , 
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
(-1) * isnull(SettlementDiscount,0)  as [TotalIncl], 
DM3.DateCompleted, DM3.DivisionID,
DM3.ROE,DM3.Currency,
Case when isnull(DM3.UseEC,0) = 0 THEN isnull(EH.EntityCategoryID,E.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
isnull(EH.SalesConsID,E.SalesConsID)
FROM DEBTOR_PAYMENT DM
LEFT JOIN (SELECT DocID, DateCompleted,DocType,EntityID,UseEC,DivisionID,ROE,Currency,Period FROM DEBTOR_MASTER) DM3
ON DM.PaymentDocID = DM3.DocID
LEFT JOIN (SELECT Entityid, Accountnum, Company,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
ON DM3.EntityID = E.EntityID AND isnull(DM3.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum,Company,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM3.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM3.EntityID = EC.EntityContactID AND isnull(DM3.UseEC,0) = 1
LEFT JOIN (SELECT DateCreated,EntityID, DivisionID as [DivID], UseEC FROM AccOpeningBalance) AOB 
ON DM3.Entityid = AOB.EntityID AND isnull(DM3.UseEC,0) = isnull(AOB.UseEC,0) AND DM3.DivisionID = AOB.DivID
where InvoiceDocID = -1 and dm3.doctype in ('Payment Receipt', 'Supplier Payment')
and dm3.datecompleted < @date  
AND DM3.DateCompleted >= isnull(AOB.DateCreated, '1800/01/01') 

UNION ALL

--Opening balances 
SELECT  OB.EntityID, 'Opening Balance',
CASE isnull(DM.UseEC,0) when 0 then 'EN' when 1 then 'EC' END + Convert(varchar,isnull(E.AlternateCompanyID,DM.EntityID)) as [ID],
Case when isnull(DM.UseEC,0) = 0 THEN isnull(isnull(EH.AccountNum,EH.Entityid),isnull(E.AccountNum,E.Entityid)) ELSE EC.AccountNum END as [Account],        
Case when isnull(DM.UseEC,0) = 0 THEN isnull(EH.Company,E.Company) ELSE Contact END as [Company], 
OB.TotalIncl,
OB.[DateCompleted],DM.DivisionID as [DivisionID],
1 as [ROE],DM.Currency,
Case when isnull(DM.UseEC,0) = 0 THEN isnull(E.EntityCategoryID,EH.EntityCategoryID) ELSE EC.EntityCategoryID END as [EntityCategoryID],
isnull(EH.SalesConsID, E.SalesConsID)
FROM AccOpeningBalance DM
LEFT JOIN (SELECT Entityid, Accountnum, Company,IsSupplier,EntityCategoryID,SalesConsID,AlternateCompanyID FROM Entity) E
ON DM.EntityID = E.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT Entityid, Accountnum,Company,IsSupplier,EntityCategoryID,SalesConsID FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID AND isnull(DM.UseEC,0) = 0
LEFT JOIN (SELECT EntityContactid, AccountNum, isnull(firstname,'')+ ' ' + isnull(Surname,'') as [Contact],EntityCategoryID FROM EntityContact) EC
ON DM.EntityID = EC.EntityContactID AND isnull(DM.UseEC,0) = 1
LEFT JOIN (          SELECT Entityid, useec, - isnull(amtcurrent,0) as [TotalIncl], dateadd(d,0,datecreated) as [DateCompleted] FROM AccOpeningBalance
UNION ALL
SELECT Entityid, useec, - isnull(amt30,0) as [TotalIncl], dateadd(d,-30,datecreated) as [DateCompleted] FROM AccOpeningBalance
UNION ALL
SELECT Entityid, useec, - isnull(amt60,0) as [TotalIncl], dateadd(d,-60,datecreated) as [DateCompleted] FROM AccOpeningBalance
UNION ALL
SELECT Entityid, useec, - isnull(amt90,0) as [TotalIncl], dateadd(d,-90,datecreated) as [DateCompleted] FROM AccOpeningBalance
UNION ALL
SELECT Entityid, useec, - isnull(amt120,0) as [TotalIncl], dateadd(d,-120,datecreated) as [DateCompleted] FROM AccOpeningBalance
) OB
ON DM.Entityid = OB.Entityid AND isnull(dm.Useec,0) = isnull(OB.UseEc,0)
WHERE isnull(e.IsSupplier, 0) = @IsSupplier
    ) A 
   LEFT JOIN (SELECT 'EN' + convert(varchar,EntityID) as [EntID] , DateCreated FROM AccOpeningBalance ) OB
   ON A.EntityID = OB.EntID
   WHERE (OB.DateCreated is null OR A.DateCompleted >= OB.DateCreated ) OR A.DocType = 'Opening Balance'
)B
LEFT JOIN (SELECT EntityID, Switchboard, Email,InvoiceTo,accstatid, AccountNum as [Account], Company FROM Entity) E ON B.EntityID = 'EN' + convert(varchar,E.EntityID)
LEFT JOIN (Select isnull(firstname,'') + ' ' + isnull(surname,'') as [AccContact], entitycontactid from entitycontact) AccEC
on accec.entitycontactid = e.InvoiceTo
LEFT JOIN (select lookupid,value from lookup) ll
on ll.lookupid = e.accstatid
--where dbo.[fnRemoveNonNumericCharacters](B.Entityid)=@Entityid

Group By B.Entityid, Account, Company,Currency, E.Switchboard,E.Email,AccEC.AccContact,ll.value


)T
) X on X.EntityID=Z.entityid

ORDER BY [DATE]
GO