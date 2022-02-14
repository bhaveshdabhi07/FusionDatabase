SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_AccountBalance]
(
@Date datetime, @FilterEntityID bigint , @FilterDivisionID bigint, @FilterCurrency varchar(50)
)

AS
--Created by : Hal Fynn
--Created date : 2019/07/16 13:16
--Last modified by :Freddy Schlechter
--Last modified : 2022/02/14 10:33
--Fixed Credit Note calculation


--DECLARE @UserID bigint = 1
--DECLARE @Date datetime = '2021/11/19 23:59:59'
--DECLARE @FilterEntityID bigint =4055
--DECLARE @FilterDivisionID bigint = 6175
--DECLARE @FilterCurrency varchar(50) = 'false'

DECLARE @CustomerCurrency varchar(5) = (Select ER.Currency From Entity E Left Join ExchangeRates ER ON E.Currency = ER.ExchangeRateID Where E.EntityID = @FilterEntityID)

if (@FilterCurrency = 'False')
BEGIN
Set @FilterCurrency = @CustomerCurrency
END

 --'2021/11/19 23:59:59', 4055 , 6175, 'P'
DECLARE @HoldingCompanyCreditCheck bit = (Select Selected From CRMSetup Where [Description] = 'AccValid' AND Variable = 'UseHoldingCreditLimit')

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

DECLARE @HoldingCompany as TABLE (
EntityID int,
IsHolding bit
)

DECLARE @Temp as TABLE
(
DivisionID bigint,
EntityID bigint,
Invoiced money,
Paid money,
Credited money
)

INSERT INTO  @HoldingCompany
Select DISTINCT
	ISNULL(LIST.EntityID,E.EntityID),
	0
FROM Entity E
Left Join Entity ALT
ON E.AlternateCompanyID = ALT.EntityID
Left Join Entity LIST
ON ALT.EntityID = LIST.AlternateCompanyID
Where E.EntityID = @FilterEntityID
AND @HoldingCompanyCreditCheck = 1

UNION ALL

Select 
	AlternateCompanyID,
	1
From Entity E
Where E.EntityID = @FilterEntityID
AND @HoldingCompanyCreditCheck = 1

UNION ALL

Select 
	@FilterEntityID,
	1
Where ISNULL(@HoldingCompanyCreditCheck,0) = 0


/**************************************************************************************************/
--Populate a temp table
--Blank Row
INSERT INTO @Temp (DivisionID,EntityID,Invoiced,Paid,Credited)
SELECT 0,E.EntityID,0,0,0
FROM @HoldingCompany E
Where E.EntityID IS NOT NULL


--OPENING BALANCE TAKE-ON
INSERT INTO @Temp (DivisionID,EntityID,Invoiced,Paid,Credited)

SELECT OB.DivisionID, isnull(E.AlternateCompanyID, OB.EntityID), CASE WHEN isnull(E.IsSupplier,0) = 1 THEN 1 ELSE -1 END * (isnull(AmtCurrent,0) + isnull(Amt30,0) +isnull(Amt60,0) +isnull(Amt90,0) +isnull(Amt120,0))  as [Invoiced],
0 as [Paid],
0 as [Credited]
FROM AccOpeningBalance OB
LEFT JOIN (SELECT EntityID, AlternateCompanyID, isSupplier FROM Entity) E
ON OB.EntityID = E.EntityID
Left Join @HoldingCompany H
ON OB.EntityId = H.EntityID
WHERE H.EntityID IS NOT NULL
--(OB.Entityid = @FilterEntityID OR E.AlternateCompanyID = @FilterEntityID OR @FilterEntityID = 0)
AND (OB.Currency = @FilterCurrency OR @FilterCurrency = '')
AND (OB.Divisionid = @FilterDivisionID OR @FilterDivisionID = 0)

--DEBTOR/CREDITOR DOCUMENTS
INSERT INTO @Temp (DM.DivisionID, EntityID,Invoiced,Paid,Credited)
SELECT DM.DivisionID, isnull(E.AlternateCompanyID, DM.EntityID),
dbo.fnFormatNumber (CASE
                WHEN DM.Doctype in ('Invoice', 'Supplier Invoice') THEN isnull(DD.TotalIncl,0)  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END
                ELSE 0
END) as [Invoiced],
dbo.fnFormatNumber(CASE
                WHEN DM.Doctype in ('Payment Receipt', 'Supplier Payment') THEN (isnull(DP.PaymentPortion,0) +isnull(DP.SettlementDiscount ,0))   / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END
ELSE 0
END) as [Paid],        
dbo.fnFormatNumber(
                CASE
                WHEN DM.Doctype in ('Credit Note', 'Supplier Credit Note') AND isnull(DM.PreviousDocID,0) = 0 THEN (isnull(DP.PaymentPortion,0) +isnull(DP.SettlementDiscount ,0))  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END
                WHEN DM.Doctype in ('Credit Note', 'Supplier Credit Note') AND isnull(DM.PreviousDocID,0) <> 0 THEN isnull(DD.TotalIncl,0)  / CASE WHEN E.IsSupplier =1 THEN 1 ELSE isnull(DM.ROE,1) END
                ELSE 0
END) 
as [Credited]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT EntityID, AlternateCompanyID, isSupplier FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN ( SELECT DocID,  Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [TotalIncl]
FROM DEBTOR_DETAIL DD
WHERE isnull(ComponentOfLineID,0) = 0
group by docid
) DD
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT * FROM DEBTOR_PAYMENT ) DP
ON DM.DocID = DP.PaymentDocID
LEFT JOIN (SELECT EntityID, DateCreated FROM AccOPENINGBALANCE ) AOB
    ON isnull(E.AlternateCompanyID, DM.EntityID) = AOB.EntityID
LEFT JOIN @HoldingCompany H
	ON DM.EntityID = H.EntityID
WHERE H.EntityID IS NOT NULL
--(DM.Entityid = @FilterEntityID OR E.AlternateCompanyID = @FilterEntityID OR @FilterEntityID = 0)
AND DM.DocType in ('Invoice', 'Supplier Invoice', 'Credit Note', 'Supplier Credit Note', 'Payment Receipt', 'Supplier Payment Receipt')
AND DM.DocStatus = 'Completed'
AND DM.DateCompleted < @Date
and (DM.DivisionID = @FilterDivisionID  OR @FilterDivisionID = 0)
AND (DM.Currency = @FilterCurrency OR @FilterCurrency = '')
AND DM.DateCompleted > isnull(AOB.DateCreated, '1800/01/01')


--INTER-LEDGER-TRANSFERS
INSERT INTO @Temp (DM.DivisionID, EntityID, Invoiced,Paid,Credited)
SELECT LAD.DivisionID, isnull(E.AlternateCompanyID, LAD.EntityID),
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
Left Join @HoldingCompany H
	ON LAD.EntityID = H.EntityID
WHERE H.EntityID IS NOT NULL
--(LAD.Entityid = @FilterEntityID OR E.AlternateCompanyID =@FilterEntityID OR @FilterEntityID = 0)
AND isnull(LAM.IsComplete,0) = 1
AND LAD.AdjustDate < @Date
and (LAD.divisionid = @FilterDivisionID OR @FilterDivisionID = 0)
AND (LAM.Currency = @FilterCurrency OR @FilterCurrency = '')
AND LAD.AdjustDate > isnull(AOB.DateCreated, '1800/01/01')

/**************************************************************************************************/
--Return report
/**************************************************************************************************/

SELECT
E.EntityID as [EntityID],
E.AccountNum as [AccountNumber],
E.Company as [AccountName],
@FilterCurrency as [Currency],
isnull(E.CreditLimit ,0) as [CreditLimit],
isnull(LPT.Value,'COD') as [PaymentTerms],
Sum(isnull(Invoiced,0)) as [Invoiced],
Sum(isnull(Paid,0)) as [Paid],
Sum(isnull(credited,0)) as [Credited],
Sum(isnull(Invoiced,0)) - Sum(isnull(Paid,0)) - Sum(isnull(credited,0)) as [Balance],
isnull(E.CreditLimit ,0) - Sum(isnull(Invoiced,0)) + Sum(isnull(Paid,0)) + Sum(isnull(credited,0)) as [AvailableCredit]
FROM @TEMP T
Left Join @HoldingCompany H
ON T.EntityID = H.EntityID AND H.IsHolding = 1
LEFT JOIN (SELECT EntityId, AccountNum, Company, CreditLimit, PaymentTerms  FROM Entity) E
ON H.Entityid = E.Entityid
LEFT JOIN Lookup LPT
ON E.PaymentTerms   = LPT.LookupID
Where E.EntityID IS NOT NULL
GROUP BY E.Company, E.EntityID, E.Accountnum,isnull(E.CreditLimit ,0),LPT.Value


ORDER BY E.Company



SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO