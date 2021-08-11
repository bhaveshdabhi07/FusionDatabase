SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create View [dbo].[V_RPT_Pastel_Payment]
as
SELECT 
	DocID, 
	[Doc. Type], 
	[Doc. No.], 
	ISNULL(LD.Value,'') as [Division], 
	CASE WHEN isnull(A.UseEC,0) = 1 then EC.AccountNum ELSE E.AccountNum END as [Account],
	CASE WHEN isnull(A.UseEC,0) = 1 then EC.Contact ELSE E.Company END as [Client],
	isnull(EH.Company,'') as [Holding Company],
	ISNULL(A.ClientPo,'') as [Customer Order Number], 
	ISNULL(Project,'') as [Project],
	ISNULL(Notes, '') as [Notes],
	Convert(varchar,Created,111) as [Created],
	Convert(varchar,[Doc. Date],111) as [Doc. Date],
	[Status], 
	U.Consultant,
	ISNULL(ExtSal.Value,'') as [Ext. Consultant], 
	Currency, 
	[R.O.E.], 
	CAST([Total Ex. VAT] as Money) as [Total Ex. VAT], 
	CAST([Total VAT] as Money) as [Total VAT],
	CAST([Total Incl. VAT] as Money) as [Total Incl. VAT],
	CAST([Est. Cost] as Money) as [Est. Cost],
	YEAR(Created) as [Created Year],
	DATENAME(MONTH ,Created) as [Create Month],
	YEAR([Doc. Date]) as [Doc Year],
	DATENAME(MONTH, [Doc. Date]) as [Doc Month],
	ISNULL([Payment Type], '') as [Payment Type],
	ISNULL(StockCode, '') as [Stock Code],
	ISNULL(StockDescription, '') as [Stock Description],
	ISNULL(Qty,0) as [QTY],
	ISNULL(Discount, '0.00%') as [Discount],
	ISNULL([Cost Ex.], 0) as [Cost Ex.],
	ISNULL([Price Ex.], 0) as [Price Ex.],
	ISNULL([Price Incl.],0) as [Price Incl.],
	ISNULL([Total Incl.], 0) as [Total Incl.],
	[GL Category] ,[Debtor],
	(Select PNumber from AccAccountingPeriod where Convert(varchar,[Doc. Date],111) between Convert(varchar,StartDate,111) and Convert(varchar,EndDate,111)  ) as [Period],
	[GLCode],
	ISNULL([Price Incl.],0) -ISNULL([Price Ex.], 0) as [VAT Amount],
	Case When ISNULL([Price Incl.],0) -ISNULL([Price Ex.], 0) > 1 then 1 Else 0 End as [VAT]
FROM 
(
	SELECT Convert(Varchar,DM.DocID) + '#' + DocType as [DocID], DocType as [Doc. Type], left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [Doc. No.], 
	DM.DivisionID as [DivisionID], DM.EntityID ,isnull(DM.UseEC,0) as [UseEC],
	[ClientPO], P.ProjectName  as [Project],	isnull(DM.Memo,'') as Notes, 
	DM.DateCreated as [Created],DM.DateCompleted as [Doc. Date],DocStatus as [Status], DM.SalesRepID as [SalesRepID],DM.CreatedBy,
	DM.Currency,convert(varchar,cast(DM.ROE as money),1) as [R.O.E.],
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1)) as [Total Ex. VAT], 
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * (([Total Incl. VAT] - [Total Ex. VAT])  / isnull(DM.ROE,1)) as [Total VAT], 
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT]  / isnull(DM.ROE,1))  as [Total Incl. VAT],
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))  as [Est. Cost],
	DM.Period, DM.BatchID, L.Value as [Payment Type],
	DD1.StockCode,
	DD1.StockDescription,
	DD1.Qty,
	convert(varchar,Cast(isnull(DD1.DiscPerc,0) as money),1) + '%' as [Discount],
	Cast(CostPriceEx as MONEY ) as [Cost Ex.],
	Cast(PriceEx as MONEY) as [Price Ex.], 
	Cast(PriceEx * (DD1.TAX /100 + 1) as MONEY) as [Price Incl.],
	Cast(PriceEx * Qty * (DD1.TAX /100 + 1) as MONEY) as [Total Incl.],
	Jon.[GL Category] ,
	'D' as [Debtor],
	LG.[GLCode] as [GLCode]
	FROM DEBTOR_MASTER DM
	LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)) as [Total Ex. VAT],
	             Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
	             Cast(sum(isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
	             Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
	             FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by Docid) DD
	ON DM.DocID = DD.Docid
	LEFT JOIN DEBTOR_DETAIL DD1 ON DD1.DocID = DM.DocID 
	LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
	ON DM.DocID = SD.DocID
	LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
	ON DM.ProjectID = P.ProjectID
	LEFT JOIN Lookup L ON L.LookupID = DM.PaymentTypeID
	Left Join AccStock ACS on ACS.StockID=DD1.StockID
	Left Join 
	(
	SELECT LookupID, Value as [GL Category] 
FROM Lookup 
where class like 'JournalType' 
 
UNION ALL

SELECT -1, 'ACCOUNTS RECEIVABLE'

UNION ALL

SELECT -2, 'OUTPUT VAT CONTROL' 

UNION ALL

SELECT -3, 'COST OF SALES' 

UNION ALL

SELECT -4, 'INVENTORY' 

UNION ALL

SELECT -5, 'INPUT VAT CONTROL' 

UNION ALL

SELECT -6, 'BANK' 

UNION ALL

SELECT -8, 'FOREIGN EXCHANGE' 

UNION ALL

SELECT -9, 'ACCOUNTS PAYABLE' 

UNION ALL

SELECT -10, 'UN-RECEIVED INVENTORY' 

UNION ALL

SELECT -11, 'PREPAID EXPENSE' 

UNION ALL

SELECT -12, 'CAPITAL' 

UNION ALL

SELECT -13, 'INVENTORY ADJUSTMENT' 

UNION ALL

SELECT -14, 'CAPITAL INPUT VAT CONTROL' 

UNION ALL

SELECT -15, 'CAPITAL OUTPUT VAT CONTROL' 

UNION ALL

SELECT -16, 'DISCOUNT ALLOWED' 

UNION ALL

SELECT -17, 'DISCOUNT RECEIVED' 

UNION ALL

SELECT -18, 'OPENING BALANCE' 

	)  Jon On Jon.LookupID=ACS.JournalID
	
Left Join [AccGLCode] LG on LG.[GLCategoryID]=Jon.LookupID
	UNION ALL

	SELECT convert(varchar,DM.DocID) + '#Transfer##' + Convert(varchar,DD.LineID) as [DocID], 
	CASE WHEN isnull(DM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(DM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END as [Doc. Type],
	left('00000000', 8- len(DM.Docid)) + convert(varchar,DM.Docid) as [Doc. No.],
	DD.DivisionID as [DivisionID],	DD.EntityID, 0 as [UseEC], 
	DD.Notes as [ClientPO], null as [Project], DM.TransNotes , DM.DateCreated as [Created],DD.AdjustDate as [Doc. Date],
	CASE WHEN isnull(DM.IsComplete,0) = 1 then 'Completed' else 'Open' END as [Status],
	DM.CreatedBy,DM.CreatedBy,
	isnull(DM.Currency,'') as [Currency],
	DM.ROE as [R.O.E.],
	(isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1) as [Total Ex. VAT],
	0 as [Total VAT],
	(isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1) as [Total Incl. VAT],
	0 as [Est. Cost],
	(SELECT top 1 AccPeriodID FROM ACCAccountingPeriod where DD.AdjustDate between StartDate and EndDate), null as [BatchId],
	null, null, null, null, null, null, null, null, null,null,null,null
	FROM LEDGER_ADJUST_MASTER DM
	LEFT JOIN LEDGER_ADJUST_DETAIL DD 
	ON DM.DocID = DD.DocID
	LEFT JOIN (SELECT EntityID, Company, Issupplier FROM Entity) E 
	ON DD.Entityid = E.Entityid
	WHERE (isnull(DM.IsInterAccountTransfer,0) = 1 OR isnull(DM.IsInterLedgerTransfer,0) = 1 )
	AND isnull(E.Issupplier,0) = 0
	AND isnull(DD.EntityID,0) <> 0
) A
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Users) U
	On A.SalesRepID = U.UserID
LEFT JOIN (SELECT LookupID, Value FROM Lookup where class ='Divisions') LD
	ON A.DivisionID = LD.LookupID
LEFT JOIN (SELECT EntityID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityID) ELSE Accountnum END as [AccountNum], Company,SalesConsID, AlternateCompanyID FROM Entity) E
	ON A.EntityID = E.EntityID AND isnull(A.useEC,0) = 0
LEFT JOIN (SELECT EntityID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityID) ELSE Accountnum END as [AccountNum], Company,SalesConsID FROM Entity) EH
	ON E.AlternateCompanyID = EH.EntityID AND isnull(A.useEC,0) = 0
LEFT JOIN (SELECT EntityContactID, CASE WHEN isnull(Accountnum,'') ='' THEN Convert(varchar,EntityContactID) ELSE Accountnum END as [AccountNum],isnull(Firstname,'') + ' ' + isnull(surname,'') as [Contact] FROM EntityContact) EC
	ON A.Entityid = EC.EntityContactID AND isnull(A.useEC,0) = 1
LEFT JOIN (SELECT lookupid,value FROM Lookup where class = 'salescons') ExtSal
	ON E.SalesConsID = ExtSal.lookupid
WHERE A.[Doc. Type] not like 'Delete%' 
and [Doc. Type] in ('Payment Receipt') and [Status]='Completed'




GO