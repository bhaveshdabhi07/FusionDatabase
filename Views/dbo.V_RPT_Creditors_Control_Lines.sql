SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_Creditors_Control_Lines]
AS 
SELECT Distinct 
	DocID, 
	[Doc. Type], 
	[Doc. No.], 
	LD.Value as [Division], 
	CASE WHEN isnull(A.UseEC,0) = 1 then EC.AccountNum ELSE E.AccountNum END as [Account],
	CASE WHEN isnull(A.UseEC,0) = 1 then EC.Contact ELSE E.Company END as [Supplier],
	isnull(EH.Company,'') [Holding Company],
	ISNULL(A.ClientPo,'') as [Ref.], 
	ISNULL(Notes, '') as [Notes],
	Convert(varchar,Created,111) as [Created],
	Convert(varchar,[Doc. Date],111) as [Doc. Date],
	ISNULL([Status], '') as [Status],
	ISNULL(U.Consultant,'') as [Consultant],
	ISNULL(ExtSal.Value,'') as [Ext. Consultant], 
	Currency, 
	[R.O.E.], 
	CAST([Total Ex. VAT] AS MONEY) as [Total Ex. VAT], 
	CAST([Total VAT] AS MONEY) as [Total VAT],
	CAST([Total Incl. VAT] AS MONEY) as [Total Incl. VAT],
	ISNULL(StockCode, '') as [Stock Code],
	ISNULL(StockDescription, '') as [Stock Description],
	ISNULL(Qty,0) as [QTY],
	ISNULL(Discount, '0.00%') as [Discount],
	ISNULL([Cost Ex.], 0) as [Cost Ex.],
	ISNULL([Price Ex.], 0) as [Price Ex.],
	ISNULL([Price Incl.],0) as [Price Incl.],
	ISNULL([Total Incl.], 0) as [Total Incl.],
	[Other 1],
	[Other 2],
	[Other 3],
	[Other 4],
	[Other 5],
	[Other 6],
	[Other 7],
	[Other 8],
	[Other 9],
	YEAR(Created) as [Created Year],
	DATENAME(MONTH ,Created) as [Create Month],
	YEAR([Doc. Date]) as [Doc Year],
	DATENAME(MONTH, [Doc. Date]) as [Doc Month]
FROM 
(
	SELECT Convert(Varchar,DM.DocID) + '#' + DocType as [DocID], DocType as [Doc. Type], left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [Doc. No.], 
	DM.DivisionID as [DivisionID], DM.EntityID ,isnull(DM.UseEC,0) as [UseEC],
	[ClientPO], P.ProjectName  as [Project],	isnull(DM.Memo,'') as Notes, 
	DateCreated as [Created],DateCompleted as [Doc. Date],DocStatus as [Status], DM.SalesRepID as [SalesRepID],DM.CreatedBy,
	DM.Currency,convert(varchar,cast(DM.ROE as money),1) as [R.O.E.],
	CASE doctype when 'Supplier Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / Case WHEN DM.DocType = 'Supplier Payment' THEN isnull(DM.ROE,1) ELSE 1 END) as [Total Ex. VAT], 
	CASE doctype when 'Supplier Credit Note' then -1 ELSE 1 END * (([Total Incl. VAT] - [Total Ex. VAT])  / Case WHEN DM.DocType = 'Supplier Payment' THEN isnull(DM.ROE,1) ELSE 1 END) as [Total VAT], 
	CASE doctype when 'Supplier Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT]  / Case WHEN DM.DocType = 'Supplier Payment' THEN isnull(DM.ROE,1) ELSE 1 END)  as [Total Incl. VAT],
	DM.Period, CDD.ClientID, CDD.ProjectID,
	DD1.StockCode,
	DD1.StockDescription,
	DD1.Qty,
	convert(varchar,Cast(isnull(DD1.DiscPerc,0) as money),1) + '%' as [Discount],
	Cast(CostPriceEx as MONEY ) as [Cost Ex.],
	Cast(PriceEx as MONEY) as [Price Ex.], 
	Cast(PriceEx * (DD1.TAX /100 + 1) as MONEY) as [Price Incl.],
	Cast(PriceEx * Qty * (DD1.TAX /100 + 1) as MONEY) as [Total Incl.],
	O1.Value as [Other 1],
	O2.Value as [Other 2],
	O3.Value as [Other 3],
	DM.CreditorOther4 as [Other 4],
	DM.CreditorOther5 as [Other 5],
	DM.CreditorOther6 as [Other 6],
	CONVERT(VARCHAR, DM.CreditorOther7, 111)  as [Other 7],
	CONVERT(VARCHAR, DM.CreditorOther8, 111)  as [Other 8],
	CONVERT(VARCHAR, DM.CreditorOther9, 111)  as [Other 9]
	FROM CREDITOR_MASTER DM
	LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)) as [Total Ex. VAT],
	             Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
	             Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
	             FROM CREDITOR_DETAIL Group by Docid) DD
	ON DM.DocID = DD.Docid
	LEFT JOIN CREDITOR_DETAIL DD1 ON DD1.DocID = DM.DocID 
	LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
	ON DM.DocID = SD.DocID
	LEFT JOIN (SELECT DocID, ClientID, ProjectID FROM CREDITOR_DETAIL) CDD
	ON DM.DocID= CDD.DocID
	LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
	ON DM.ProjectID = P.ProjectID
	LEFT JOIN Lookup O1 ON O1.LookupID = DM.CreditorOther1
	LEFT JOIN Lookup O2 ON O2.LookupID = DM.CreditorOther2
	LEFT JOIN Lookup O3 ON O3.LookupID = DM.CreditorOther3

	UNION ALL

	SELECT convert(varchar,DM.DocID) + '#Transfer##' + Convert(varchar,DD.LineID) as [DocID], 
	CASE WHEN isnull(DM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(DM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END as [Doc. Type],
	left('00000000', 8- len(DM.Docid)) + convert(varchar,DM.Docid) as [Doc. No.],
	DD.DivisionID as [DivisionID],	DD.EntityID, 0 as [UseEC], 
	DD.Notes as [ClientPO], null as [Project], DM.TransNotes , DM.DateCreated as [Created],DD.AdjustDate as [Doc. Date],
	CASE WHEN isnull(DM.IsComplete,0) = 1 then 'Completed' else 'Open' END as [Status],
	DM.CreatedBy,DM.CreatedBy,
	isnull(DM.Currency,'') as [Currency],
	isnull(DM.ROE,1) as [R.O.E.],
	((isnull(DD.Credit,0) - isnull(DD.Debit,0) )) / isnull(DM.ROE,1) as [Total Ex. VAT],
	0 as [Total VAT],
	((isnull(DD.Credit,0) - isnull(DD.Debit,0) )) / isnull(DM.ROE,1) as [Total Incl. VAT],
	(SELECT top 1 AccPeriodID FROM ACCAccountingPeriod where DD.AdjustDate between StartDate and EndDate),
	null as [ClientID], null as [ProjectID], null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null
	FROM LEDGER_ADJUST_MASTER DM
	LEFT JOIN LEDGER_ADJUST_DETAIL DD 
	ON DM.DocID = DD.DocID
	LEFT JOIN (SELECT EntityID, Company, Issupplier FROM Entity) E 
	ON DD.Entityid = E.Entityid
	WHERE (isnull(DM.IsInterAccountTransfer,0) = 1 OR isnull(DM.IsInterLedgerTransfer,0) = 1)
	AND isnull(E.Issupplier,0) = 1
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
LEFT JOIN (SELECT EntityID, Company FROM Entity) ECli ON A.ClientID = ECli.EntityID
LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P ON A.ProjectID = P.ProjectID
WHERE A.[Doc. Type] not like 'Delete%'

GO