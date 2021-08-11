SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_Creditors_Control]
AS 

SELECT Distinct DocID, [Doc. Type], [Doc. No.], LD.Value as [Division], 
CASE WHEN isnull(A.UseEC,0) = 1 then EC.AccountNum ELSE E.AccountNum END as [Account],
CASE WHEN isnull(A.UseEC,0) = 1 then EC.Contact ELSE E.Company END as [Supplier],
isnull(EH.Company,'') [Holding Company],
A.ClientPo as [Ref.], Notes, 
Convert(varchar,Created,111) as [Created],Convert(varchar,[Doc. Date],111) as [Doc. Date],
[Status], U.Consultant,ExtSal.Value as [Ext. Consultant], Currency, [R.O.E.], 
CAST([Total Ex. VAT] AS MONEY) as [Total Ex. VAT], 
CAST([Total VAT] AS MONEY) as [Total VAT],
CAST([Total Incl. VAT] AS MONEY) as [Total Incl. VAT],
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
	DM.Period, CDD.ClientID, CDD.ProjectID
	FROM CREDITOR_MASTER DM
	LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)) as [Total Ex. VAT],
	             Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
	             Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
	             FROM CREDITOR_DETAIL Group by Docid) DD
	ON DM.DocID = DD.Docid
	LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
	ON DM.DocID = SD.DocID
	LEFT JOIN (SELECT DocID, ClientID, ProjectID FROM CREDITOR_DETAIL) CDD
	ON DM.DocID= CDD.DocID
	LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
	ON DM.ProjectID = P.ProjectID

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
	null as [ClientID], null as [ProjectID]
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
--{where}
WHERE A.[Doc. Type] not like 'Delete%'



GO