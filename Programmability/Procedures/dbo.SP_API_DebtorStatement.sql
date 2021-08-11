SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_DebtorStatement] 
(
@UserID bigint, @Date datetime, @FilterClientID bigint , @FilterDivisionID bigint, @FilterCurrency varchar(50), @ShowStock as bit = 0
)

AS
--Created by		:	Hal Fynn
--Created date		:	2019/02/21 14:31
--Last modified by	:	Hal Fynn
--Last modified		:	2019/11/07 11:09

/*
DECLARE @UserID bigint = 1
DECLARE @Date datetime = getdate()
DECLARE @FilterClientID bigint = 0
DECLARE @FilterDivisionID bigint = 0
DECLARE @FilterCurrency varchar(50) = 'R'
DECLARE @ShowStock as bit = 1
*/
 

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

IF OBJECT_ID('tempdb..#Statement') IS NOT NULL
BEGIN    
	DROP TABLE #Statement
END


CREATE TABLE #Statement 
(
DivisionID bigint,
EntityID bigint,
ProjectID bigint,
DocNo varchar(4000),
DocDate Date,
DocID Bigint,
PreviousDocID bigint,
StockID bigint,
Descr varchar(4000),
Ref varchar(4000),
Invoiced money,
Paid money,
Credited money
)


/**************************************************************************************************/
--Populate a temp table
--OPENING BALANCE TAKE-ON
INSERT INTO #Statement (DivisionID,EntityID,ProjectID,DocNo,DocDate, DocID,PreviousDocID,StockID,Descr,Ref,Invoiced,Paid,Credited)
SELECT OB.DivisionID, isnull(E.AlternateCompanyID, OB.EntityID), null as [ProjectID],  'Opening Balance' as [DocNo], OB.DateCreated, -1 as [Docid], -1 as [PrevDocID], 0 as [StockID], 'Opening Balance' as [Descr],null as [Ref],
CASE WHEN isnull(E.IsSupplier,0) = 1 THEN 1 ELSE -1 END * (isnull(AmtCurrent,0) + isnull(Amt30,0) +isnull(Amt60,0) +isnull(Amt90,0) +isnull(Amt120,0))  as [Invoiced],
0 as [Paid],
0 as [Credited]
FROM AccOpeningBalance OB
LEFT JOIN (SELECT EntityID, AlternateCompanyID, isSupplier FROM Entity) E
                ON OB.EntityID = E.EntityID
WHERE  (OB.Entityid = @FilterClientID OR E.AlternateCompanyID = @FilterClientID OR @FilterClientID = 0)
AND OB.Currency = @FilterCurrency
AND (OB.Divisionid = @FilterDivisionID OR @FilterDivisionID = 0)

--DEBTOR/CREDITOR DOCUMENTS
INSERT INTO #Statement (DM.DivisionID, EntityID,ProjectID,DocNo,DocDate,DocID,PreviousDocID,StockID,Descr,Ref,Invoiced,Paid,Credited)
SELECT DM.DivisionID, isnull(E.AlternateCompanyID, DM.EntityID), DM.ProjectID, /*DM.DocType + ' ' +*/ isnull(DS.Prefix,'') +  convert(varchar,DM.DocNo)  as [DocNo], DM.DateCompleted, DM.DocID, 
CASE 
                WHEN DM.Doctype in ('Invoice', 'Supplier Invoice') THEN DM.DocID
                WHEN DM.Doctype in ('Credit Note', 'Supplier Credit Note') THEN ISNULL(DP.InvoiceDocID, isnull(DM.PreviousDocID,-2))
                WHEN DM.Doctype in ('Payment Receipt', 'Supplier Payment') THEN ISNULL(DP.InvoiceDocID, -2)
END as [PrevDocID],
isnull(DD.StockID, DPSplit.StockID) as [Stockid],
DM.Descr as [Descr], DM.ClientPO as [Ref], 
dbo.fnFormatNumber (CASE 
                WHEN DM.Doctype in ('Invoice', 'Supplier Invoice') THEN isnull(DD.TotalIncl,0)  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END 
                ELSE 0
END) as [Invoiced],
dbo.fnFormatNumber(CASE 
                WHEN DM.Doctype in ('Payment Receipt', 'Supplier Payment') THEN (isnull(DP.PaymentPortion,0) +isnull(DP.SettlementDiscount ,0))   / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END 
				* (CASE WHEN @ShowStock =  0 OR isnull( DPTotal.TotalIncl,0) = 0 THEN 1 ELSE isnull(DPSplit.LineTotalIncl,0)   / isnull(DPTotal.TotalIncl,0)  END )
				ELSE 0
END) as [Paid],         
dbo.fnFormatNumber(
                CASE 
                WHEN DM.Doctype in ('Credit Note', 'Supplier Credit Note') AND isnull(DM.PreviousDocID,0) = 0 THEN (isnull(DP.PaymentPortion,0) +isnull(DP.SettlementDiscount ,0))  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END 
                WHEN DM.Doctype in ('Credit Note', 'Supplier Credit Note') AND isnull(DM.PreviousDocID,0) <> 0 THEN isnull(DD.TotalIncl,0)  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END
                ELSE 0
END) as [Credited]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT EntityID, AlternateCompanyID, isSupplier FROM Entity) E
                ON DM.EntityID = E.EntityID
LEFT JOIN (	SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl],
			CASE WHEN @ShowStock = 1 THEN DD.StockID ELSE null END as [StockID]
			FROM DEBTOR_DETAIL DD
			WHERE isnull(ComponentOfLineID,0) = 0 
			group by docid, CASE WHEN @ShowStock = 1 THEN DD.StockID ELSE null END
			) DD
                ON DD.DocID = DM.DocID
LEFT JOIN (SELECT * FROM DEBTOR_PAYMENT ) DP
                ON DM.DocID = DP.PaymentDocID 
LEFT JOIN (	SELECT DocID, StockID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [LineTotalIncl]
			FROM DEBTOR_DETAIL DD
			WHERE isnull(ComponentOfLineID,0) = 0  AND @ShowStock = 1
			group by docid, StockID
			) DPSplit
                ON DPSplit.DocID = DP.InvoiceDocID 
LEFT JOIN (	SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl]
			FROM DEBTOR_DETAIL DD
			WHERE isnull(ComponentOfLineID,0) = 0  AND @ShowStock = 1
			group by docid
			) DPTotal
                ON DPTotal.DocID = DP.InvoiceDocID 
LEFT JOIN (SELECT DivisionID, Prefix from AccDocumentSetup ) DS 
                ON DM.DivisionID = DS.DivisionID
LEFT JOIN (SELECT EntityID, DateCreated FROM AccOPENINGBALANCE ) AOB
                ON isnull(E.AlternateCompanyID, DM.EntityID) = AOB.EntityID 
WHERE  (DM.Entityid = @FilterClientID OR E.AlternateCompanyID = @FilterClientID OR @FilterClientID = 0)
AND DM.DocType in ('Invoice', 'Supplier Invoice', 'Credit Note', 'Supplier Credit Note', 'Payment Receipt', 'Supplier Payment Receipt')
AND DM.DocStatus = 'Completed'
AND DM.DateCompleted < @Date
and (DM.DivisionID = @FilterDivisionID  OR @FilterDivisionID = 0)
AND DM.Currency = @FilterCurrency
AND DM.DateCompleted > isnull(AOB.DateCreated, '1800/01/01')


--INTER-LEDGER-TRANSFERS
INSERT INTO #Statement (DM.DivisionID, EntityID, ProjectID, DocNo, DocDate,DocID,PreviousDocID,StockID,Descr,Ref,Invoiced,Paid,Credited)
SELECT LAD.DivisionID, isnull(E.AlternateCompanyID, LAD.EntityID), LAD.ProjectID,  /*'Inter-Ledger Transfer ' +*/ convert(varchar,LAM.DocID), 
LAD.AdjustDate, LAM.DocID, isnull(LAD.InvoiceDocID , -2) , CASE WHEN @ShowStock = 1 THEN -LAD.GLCodeID ELSE null END as [StockID],LAM.TransNotes, LAD.Notes,
0 as [Invoiced],
0 as [Paid],
dbo.fnFormatNumber(CASE isnull(E.IsSupplier,0) 
                WHEN 0 THEN (isnull(Credit,0) - isnull(Debit,0)) / isnull(LAM.ROE,1)
                ELSE (isnull(Debit,0) - isnull(Credit,0)) / isnull(LAM.ROE,1)
END)  as [Credited]
FROM  LEDGER_ADJUST_MASTER LAM
LEFT JOIN (SELECT * FROM LEDGER_ADJUST_DETAIL) LAD 
                ON LAM.DocID= LAD.DocID
LEFT JOIN (SELECT EntityID, IsSupplier, AlternateCompanyID FROM Entity) E
                ON LAD.EntityID = E.EntityID
LEFT JOIN (SELECT EntityID, DateCreated FROM AccOPENINGBALANCE ) AOB
                ON isnull(E.AlternateCompanyID, LAD.EntityID) = AOB.EntityID 
WHERE (LAD.Entityid = @FilterClientID OR E.AlternateCompanyID =@FilterClientID OR @FilterClientID = 0)
AND isnull(LAM.IsComplete,0) = 1
AND LAD.AdjustDate < @Date
and (LAD.divisionid = @FilterDivisionID OR @FilterDivisionID = 0)
AND LAM.Currency = @FilterCurrency
AND LAD.AdjustDate > isnull(AOB.DateCreated, '1800/01/01')


 /**************************************************************************************************/
--Group documents according to allocation (Do this x3 times to get the base document)
DECLARE @i as integer
SET @i=0 
WHILE @i < 3
BEGIN
                UPDATE #Statement
                SET 
                DocNo = TP.DocNo, 
                DocDate = TP.DocDate,
                DocID = TP.DocID,
                Descr = TP.Descr,
                Ref = TP.Ref,
                ProjectID = TP.ProjectID ,
                PreviousDocID = TP.PreviousDocID
                FROM #Statement T
                LEFT JOIN (SELECT * FROM #Statement) TP
                ON isnull(T.PreviousDocID,0) = isnull(TP.DocID,-1)
                WHERE TP.DocID is not null

                SET @i = @i + 1
END

/**************************************************************************************************/

SELECT 
Convert(varchar,T.DocDate,111) as [Date], 
E.EntityID as [ClientID],
E.AccountNum as [ClientAccountNumber],
E.Company as [Client],
T.DocID,
DM.DocType as [DocType],
T.DocNo as [InvoiceNo],
T.Descr as [InvoiceDescription],
P.ProjectNum as [ProjectNumber],
P.ProjectName as [ProjectName],
T.Ref,
T.StockID,
isnull(STK.StockCode, GLC.GLCode) as [Code],
isnull(STK.StockDescription, LST.[Value]) as [Description],
LST.[Value]  as [Type],
dbo.fnFormatNumber(Sum(isnull(Invoiced,0))) as [Invoiced],
dbo.fnFormatNumber(Sum(isnull(Paid,0))) as [Paid],
dbo.fnFormatNumber(Sum(isnull(credited,0))) as [Credited],
dbo.fnFormatNumber(Sum(isnull(Invoiced,0)) - Sum(isnull(Paid,0)) - Sum(isnull(credited,0))) as [Outstanding]
FROM #Statement T
LEFT JOIN (SELECT EntityId, AccountNum, Company FROM Entity) E
                ON T.Entityid = E.Entityid
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects) P
                ON T.ProjectID = P.ProjectID 
LEFT JOIN (SELECT StockID, StockCode, StockDescription, StockType FROM AccStock) STK
				ON T.StockID = STK.StockID
LEFT JOIN (SELECT GLCodeID, GLCode, GLCategoryID FROM AccGLCode) GLC
				ON  - T.StockID = GLC.GLcodeID
LEFT JOIN (SELECT * FROM Lookup) LST
				ON isnull(STK.StockType, GLC.GLCategoryID ) = LST.LookupID 
LEFT JOIN (SELECT DocID, DocType FROM DEBTOR_MASTER) DM
	ON T.DocID = DM.DocID 
GROUP BY DocDate ,E.Company,T.DocNo,T.Descr, P.ProjectID, P.ProjectName, T.Ref, E.EntityID, E.Accountnum, P.ProjectNum,isnull(STK.StockCode, GLC.GLCode), isnull(STK.StockDescription, LST.[Value]), T.StockID, LST.[Value], T.DocID, DM.DocType 
HAVING round(Sum(isnull(Invoiced,0)) - Sum(isnull(Paid,0)) - Sum(isnull(credited,0)),2) <> 0

ORDER BY E.Company,DocDate, T.DocID 

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO