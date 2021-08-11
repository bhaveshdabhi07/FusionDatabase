SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[sp_Section18Create]
        @startdate datetime,
        @enddate datetime,
        @UserID as Int
as

insert into Section_28
(
EntityID,
StartDate,
EndDtae,
UserID
)


SELECT DISTINCT 
A.EntityID
,@startdate
,@enddate
,@UserID
--dbo.fnFormatNumber([Est. Cost]) as [Est. Cost]
FROM 
(
	SELECT Convert(Varchar,DM.DocID) + '#' + DocType as [DocID], DocType as [Doc. Type], left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [Doc. No.], DM.PaymenttypeID, 
	DM.DivisionID as [DivisionID], DM.EntityID ,isnull(DM.UseEC,0) as [UseEC],
	[ClientPO],P.ProjectID,P.ProjectNum, P.ProjectName  as [Project],	isnull(DM.Memo,'') as Notes, 
	DateCreated as [Created],DateCompleted as [Doc. Date],DM.LastUpdated,  DocStatus as [Status], DM.SalesRepID as [SalesRepID],DM.CreatedBy,
	DM.Currency,convert(varchar,cast(DM.ROE as money),1) as [R.O.E.],
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1)) as [Total Ex. VAT], 
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * (([Total Incl. VAT] - [Total Ex. VAT])  / isnull(DM.ROE,1)) as [Total VAT], 
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT]  / isnull(DM.ROE,1))  as [Total Incl. VAT],
	CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))  as [Est. Cost],
	DM.Period, DM.BatchID,
	CDD.Comments AS [Comments],
	DM.Descr as [Description],
	DM.Address,DM.City,DM.Region,DM.Country,DM.Code
	,DM.Courier
	,ISNULL(EC.Cell,EC.Phone1) as  [Cell]
	,ISNULL(EC.Phone1,EC.Cell) as  [Phone]
	,ISNULL(EC.email,'') as  [Email]
	,(select Isnull(Value,'') from Lookup where LookupID= (Select Top 1 buscatid from entity where entityid=DM.entityid))as [Business Cat]
	FROM DEBTOR_MASTER DM
	LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [Total Ex. VAT],
	             Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
	             Cast(sum(isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
	             Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
	             FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by Docid) DD
	ON DM.DocID = DD.Docid
	LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
	ON DM.DocID = SD.DocID
	LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum From Projects) P
	ON DM.ProjectID = P.ProjectID
	LEFT JOIN (SELECT DocID, Comments FROM Debtor_Detail)CDD ON DM.DocID = CDD.DocID
	Left Join EntityContact  EC on EC.EntityContactID =DM.AttentionOf 
		
	UNION ALL

	SELECT convert(varchar,DM.DocID) + '#Transfer##' + Convert(varchar,DD.LineID) as [DocID], 
	CASE WHEN isnull(DM.IsInterAccountTransfer,0) = 1 THEN 'Inter-Account Transfer' WHEN isnull(DM.IsInterLedgerTransfer,0) = 1 THEN 'Inter-Ledger Transfer' END as [Doc. Type],
	left('00000000', 8- len(DM.Docid)) + convert(varchar,DM.Docid) as [Doc. No.], NULL AS PaymenttypeID, 
	DD.DivisionID as [DivisionID],	DD.EntityID, 0 as [UseEC], 
	DD.Notes as [ClientPO], null as [ProjectID],null as [ProjectNum], null as [Project], DM.TransNotes , DM.DateCreated as [Created],DD.AdjustDate as [Doc. Date],
	DM.LastEditedDate,
	CASE WHEN isnull(DM.IsComplete,0) = 1 then 'Completed' else 'Open' END as [Status],
	DM.CreatedBy,DM.CreatedBy,
	isnull(DM.Currency,'') as [Currency],
	DM.ROE as [R.O.E.],
	(isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1) / (isnull(DM.Tax,0) /100 +1) as [Total Ex. VAT],
	((isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1) / (isnull(DM.Tax,0) /100 +1) )* (isnull(DM.Tax,0) /100) as [Total VAT],
	(isnull(DD.Debit,0) - isnull(DD.Credit,0)) / isnull(DM.ROE,1)  as [Total Incl. VAT],
	0 as [Est. Cost],
	(SELECT top 1 AccPeriodID FROM ACCAccountingPeriod where DD.AdjustDate between StartDate and EndDate), null as [BatchId],
	'' AS [Comments],
	'' as [Description],
	''address	,'' City,'' Region, '' Country,'' Code
	,''Courier
	,'' as  [Cell]
	,'' as  [Phone]
	,'' as  [Email]
	,'' as [Business Cat]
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
LEFT JOIN 
	(
		SELECT lookupid, value, 1 AS UseEC FROM Lookup where class = 'salescons'
		Union All
		Select DISTINCT S.StaffID As LookupID, S.SalesRep AS Value , 0 AS UseEC from Entity E Left Join (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SalesRep] FROM Staff) S on E.SalesconsID = S.StaffID 

	) ExtSal
    ON E.SalesConsID = ExtSal.lookupid AND ExtSal.UseEC = ISNULL(A.UseEC, 0)
where (convert(Varchar,Created,103) between convert(Varchar,@startdate,103) AND convert(Varchar,@enddate,103) ) and  (A.[Doc. Type] like 'Payment Receipt')

--ORDER BY A.DocID desc
GO