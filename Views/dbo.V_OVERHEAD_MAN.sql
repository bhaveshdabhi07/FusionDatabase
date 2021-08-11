SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_OVERHEAD_MAN]
AS
SELECT Distinct AccOverheadID,OH.DivisionID as [DivisionID],Division, OH.EntityID as [EntityID],OH.Company as [PayTo],
OH.ProjectID as [JobNo],P.ProjectName As [JobName], OH.StockID, StockCode as [StockCode],  StockDescription as [Description],
OH.Qty, OH.VAt as [VATPercent],OH.PriceEx,OH.PaymentType, OH.CreatedBy, OH.comments, Oh.PaymentRef,
GLC.GLCode as [GLCode],[Journal] as [GLGroup], convert(Varchar,DateCreated,103) as [DateCreated],
case isnull(ispaid,0) when 0 then '' when 1 then convert(varchar, datepaid,103) end as [DatePaid],
convert(varchar,isnull(TotalEx,0),1) as [TotalExVAT], convert(varchar,isnull(TotalVat,0),1) as [TotalVAT],
convert(varchar,isnull(TotalInc,0),1) as [TotalIncVAT]
FROM AccOVERHEAD OH
LEFT JOIN (SELECT EntityID,Company from Entity) E
on OH.EntityID = E.Entityid
LEFT JOIN (SELECT StockID, StockCode,StockDescription, JournalID, SubJournalID FROM AccStock)STK
ON OH.StockID = Stk.Stockid  
LEFT Join (
SELECT LookupID, Value as [Journal]  FROM Lookup  where class like 'JournalType'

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

SELECT -13, 'INVENTORY EXPENSE'

UNION ALL

SELECT -14, 'CAPITAL INPUT VAT CONTROL'

UNION ALL

SELECT -15, 'CAPITAL OUTPUT VAT CONTROL'

) L
ON Stk.JournalID = L.LookupID
LEFT Join (SELECT LookupID, Value as [Division] From Lookup) Div
ON OH.DivisionID = Div.LookupID
LEFT JOIN (SELECT ProjectID,ProjectName from Projects) P
on OH.ProjectID = P.ProjectID
LEFT JOIN (SELECT * FROM AccGLCode) GLC
ON STK.JournalID = GLC.GLCategoryID
AND CASE
WHEN AccType  ='Payment Receipt' AND isnull(IsTaxPayment,0) = 0 AND isnull(IsTaxRefund,0) = 1 AND isnull(IsCapitalInc,0) = 0 AND isnull(IsCapitalDraw,0) = 0 THEN 'ASSET'
WHEN AccType  ='Supplier Payment' AND isnull(IsTaxPayment,0) = 1 AND isnull(IsTaxRefund,0) = 0 AND isnull(IsCapitalInc,0) = 0 AND isnull(IsCapitalDraw,0) = 0  THEN 'LIABILITY'
WHEN AccType  ='Payment Receipt' THEN 'OTHER INCOME'
WHEN AccType  ='Supplier Payment' THEN 'EXPENSE'
WHEN AccType  ='Transfer' THEN 'CAPITAL'
END = GLC.GLType
AND (OH.DivisionID = GLC.DivisionID OR GLC.DivisionID =0)
GO