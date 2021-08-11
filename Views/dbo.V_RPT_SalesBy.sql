SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_SalesBy] 
AS
SELECT 
DocID, 
[Doc. Type], 
[Doc. No.], 
LD.Value as [Division], 
CASE WHEN isnull(A.UseEC,0) = 1 then EC.AccountNum ELSE E.AccountNum END as [Account],
CASE WHEN isnull(A.UseEC,0) = 1 then EC.Contact ELSE E.Company END as [Client],
isnull(EH.Company,'') as [Holding Company],
A.ClientPo as [Customer Order Number], 
Project,Notes, 
Convert(varchar,Created,111) as [Created],
Convert(varchar,[Doc. Date],111) as [Doc. Date],
[Status], 
U.Consultant,
ExtSal.Value as [Ext. Consultant], 
A.StockCode as [Code], 
A.StockDescription as [Description],
ST.Value as [Stock Type],
LL.Value as [Sub Type],
Currency, 
[R.O.E.], 
Qty,
DATENAME(MONTH, [Doc. Date]) as [Month],
YEAR([Doc. Date]) as [Year],
ROUND(CAST([Total Ex. VAT] as MONEY),2) as [Total Ex. VAT], 
ROUND(CAST([Total VAT] as MONEY),2) as [Total VAT],
ROUND(CAST([Total Incl. VAT] as MONEY),2) as [Total Incl. VAT],
ROUND(CAST([Est. Cost] as MONEY),2) as [Est. Cost],
ROUND(CAST([Profit] as MONEY),2) as [Profit],
ROUND(CAST((CASE [Est. Cost] WHEN 0 THEN 0 ELSE [Profit] / [Est. Cost] END * 100) as MONEY),2) as [Margin %],
ROUND(CAST((
CASE [Total Ex. VAT] WHEN 0 THEN 0 ELSE 
(CASE [Est. Cost] WHEN 0 THEN 0 ELSE ([Total Ex. VAT] - [Est. Cost]) / [Total Ex. VAT] END * 100) 
END) as MONEY),2) as [GP]
FROM 
(
    SELECT Convert(Varchar,DD.LineID) + '#' + DocType as [DocID], DocType as [Doc. Type], left('00000000', 8- len(DM.DocNo)) + convert(varchar,DM.DocNo) as [Doc. No.], 
    DM.DivisionID as [DivisionID], DM.EntityID ,isnull(DM.UseEC,0) as [UseEC],
    [ClientPO], P.ProjectName  as [Project],    isnull(DM.Memo,'') as Notes, 
    DateCreated as [Created],
    DateCompleted as [Doc. Date],
    DocStatus as [Status], 
    DM.SalesRepID as [SalesRepID],
    DM.CreatedBy,
    DM.Currency,convert(varchar,cast(DM.ROE as money),1) as [R.O.E.],
    DD.StockCode, 
    DD.StockDescription,
    DD.QTY,
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1)) as [Total Ex. VAT], 
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * (([Total Incl. VAT] - [Total Ex. VAT])  / isnull(DM.ROE,1)) as [Total VAT], 
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Incl. VAT]  / isnull(DM.ROE,1))  as [Total Incl. VAT],
    CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))  as [Est. Cost],
     (
        CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1))
        -
        CASE doctype when 'Credit Note' then -1 ELSE 1 END * ([Est. Cost]  / isnull(DM.ROE,1))
    ) as [Profit],
    DM.Period, DM.BatchID, DD.StockID
    FROM DEBTOR_MASTER DM
    LEFT JOIN (SELECT LineID, DocID, StockID, StockCode,StockDescription,
Qty,
                (PriceEx * Qty * ((100 - isnull(Discperc,0))/100)) as [Total Ex. VAT],
                 (PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
                 Cast((isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
                 (PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
                 FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 ) DD
    ON DM.DocID = DD.Docid
    LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
    ON DM.DocID = SD.DocID
    LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
    ON DM.ProjectID = P.ProjectID
        

) A
LEFT JOIN (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Users) U
    On A.SalesRepID = U.StaffID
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
LEFT JOIN AccStock STK ON STK.StockID = A.StockID
LEFT JOIN Lookup ST ON ST.LookupID = STK.StockType
LEFT JOIN LinkLookup LL ON LL.LinkedTo = STK.SubTypeID AND LL.LinkedTo = ST.LookupID
WHERE A.Created BETWEEN DATEADD(YEAR, -2, GETDATE()) AND GETDATE()
AND [Doc. Type] in ('Sales Order', 'Invoice')
AND [Doc. Type] IS NOT NULL

GO