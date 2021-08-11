SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_PurchaseByProductReport] AS

--cv_PurchasesByProduct
SELECT
DocID
   ,[Doc. Type]
   ,[Doc. No.]
   ,LD.Value AS [Division]
   ,CASE
WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.AccountNum
ELSE E.AccountNum
END AS [Account]
   ,CASE
WHEN ISNULL(A.UseEC, 0) = 1 THEN EC.Contact
ELSE E.Company
END AS [Supplier]
   ,ISNULL(EH.Company, '') AS [Holding Company]
   ,A.ClientPo AS [Ref. Number]
   ,Project
   ,Notes
   ,CONVERT(VARCHAR, Created, 111) AS [Created]
   ,CONVERT(VARCHAR, [Doc. Date], 111) AS [Doc. Date]
   ,[Status]
   ,U.Consultant
   ,LLC.Value AS [Container]
   ,[Type]
   ,[Sub Type]
   ,StockCode AS [Code]
   ,StockDescription AS [Description]
   ,A.[Stock Additional 1]
   ,A.[Stock Additional 2]
   ,A.[Stock Additional 3]
   ,A.[Stock Additional 4]
   ,A.[Stock Additional 5]
   ,A.[Stock Additional 6]
   ,A.[Stock Additional 7]
   ,A.[Stock Additional 8]
   ,A.[Stock Additional 9]
   ,A.[Stock Additional 10]
   ,A.[Comments]
   ,L.Value AS [GL Group]
   ,dbo.fnFormatNumber([Qty]) AS [Qty]
   ,Currency
   ,[R.O.E.]
   ,dbo.fnFormatNumber([Total Ex. VAT]) AS [Total Ex. VAT]
   ,dbo.fnFormatNumber([Total VAT]) AS [Total VAT]
   ,dbo.fnFormatNumber([Total Incl. VAT]) AS [Total Incl. VAT]
   ,dbo.fnFormatNumber([Est. Cost]) AS [Est. Cost]
   ,dbo.fnFormatNumber([Profit]) AS [Profit]
   ,dbo.fnFormatNumber(CASE [Est. Cost]
WHEN 0 THEN 0
ELSE [Profit] / [Est. Cost]
END * 100) AS [Margin %]
   ,dbo.fnFormatNumber(

CASE [Total Ex. VAT]
WHEN 0 THEN 0
ELSE (CASE [Est. Cost]
WHEN 0 THEN 0
ELSE ([Total Ex. VAT] - [Est. Cost]) / [Total Ex. VAT]
END * 100)
END

) AS [GP]

FROM (SELECT
CONVERT(VARCHAR, DD.LineID) + '#' + DocType AS [DocID]
   ,DocType AS [Doc. Type]
   ,LEFT('00000000', 8 - LEN(DM.DocNo)) + CONVERT(VARCHAR, DM.DocNo) AS [Doc. No.]
   ,DM.DivisionID AS [DivisionID]
   ,DM.EntityID
   ,ISNULL(DM.UseEC, 0) AS [UseEC]
   ,[ClientPO]
   ,ISNULL(P.ProjectNum + ' - ', '') + P.ProjectName AS [Project]
   ,ISNULL(DM.Memo, '') AS Notes
   ,DateCreated AS [Created]
   ,DateCompleted AS [Doc. Date]
   ,DocStatus AS [Status]
   ,DM.SalesRepID AS [SalesRepID]
   ,DM.CreatedBy
   ,DM.Currency
   ,CONVERT(VARCHAR, CAST(DM.ROE AS MONEY), 1) AS [R.O.E.]
   ,DD.StockCode
   ,DD.StockDescription
   ,DD.Comments
   ,DD.Qty
   ,STK.JournalID
   ,CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * ([Total Ex. VAT] / ISNULL(DM.ROE, 1)) AS [Total Ex. VAT]
   ,CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * (([Total Incl. VAT] - [Total Ex. VAT]) / ISNULL(DM.ROE, 1)) AS [Total VAT]
   ,CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * ([Total Incl. VAT] / ISNULL(DM.ROE, 1)) AS [Total Incl. VAT]
   ,CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * ([Est. Cost] / ISNULL(DM.ROE, 1)) AS [Est. Cost]
   ,(
CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * ([Total Ex. VAT] / ISNULL(DM.ROE, 1))
-
CASE doctype
WHEN 'Supplier Credit Note' THEN -1
ELSE 1
END * ([Est. Cost] / ISNULL(DM.ROE, 1))
) AS [Profit]
   ,DM.Period
   ,DD.ContainerID
   ,LST.Value AS [Type]
   ,LLSST.Value AS [Sub Type]
   ,DD.StockID
   ,STK.[Stock Additional 1]
   ,STK.[Stock Additional 2]
   ,STK.[Stock Additional 3]
   ,STK.[Stock Additional 4]
   ,LAdd5.[Value] AS [Stock Additional 5]
   ,LAdd6.[Value] AS [Stock Additional 6]
   ,STK.[Stock Additional 7]
   ,STK.[Stock Additional 8]
   ,LAdd9.[Value] AS [Stock Additional 9]
   ,LAdd10.[Value] AS [Stock Additional 10]
FROM CREDITOR_MASTER DM
LEFT JOIN (SELECT
LineID
   ,DocID
   ,StockID
   ,StockCode
   ,StockDescription
   ,ProjectID
   ,ContainerID
   ,Comments
   ,(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100)) AS [Total Ex. VAT]
   ,(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(Tax, 0) / 100 + 1)) AS [Total Incl. VAT]
   ,CAST((ISNULL(CostPriceEx, 0) * qty) AS MONEY) AS [Est. Cost]
   ,(PriceEx * Qty * ((ISNULL(Discperc, 0)) / 100)) AS [Total Discount]
   ,Qty
FROM CREDITOR_DETAIL) DD
ON DM.DocID = DD.Docid
LEFT JOIN (SELECT
MAX(StockID) AS [StockID]
   ,DocID
   ,StockDescription
FROM CREDITOR_DETAIL
WHERE stockid = -5
GROUP BY docid
,stockdescription) SD
ON DM.DocID = SD.DocID
LEFT JOIN (SELECT
ProjectID
   ,ProjectName
   ,ProjectNum
FROM Projects) P
ON ISNULL(DD.ProjectID, DM.ProjectID) = P.ProjectID
LEFT JOIN (SELECT
StockID
   ,StockType
   ,SubTypeID
   ,JournalID
   ,Additional1 AS [Stock Additional 1]
   ,Additional2 AS [Stock Additional 2]
   ,Additional3 AS [Stock Additional 3]
   ,Additional4 AS [Stock Additional 4]
   ,Additional5 AS [Stock Additional 5]
   ,Additional6 AS [Stock Additional 6]
   ,Additional7 AS [Stock Additional 7]
   ,Additional8 AS [Stock Additional 8]
   ,Additional9 AS [Stock Additional 9]
   ,Additional10 AS [Stock Additional 10]
FROM AccStock) STK
ON DD.StockId = STK.Stockid
LEFT JOIN Lookup LST
ON STK.StockType = LST.lookupid
LEFT JOIN LinkLookup LLSST
ON STK.SubTypeID = LLSST.LinkLookupID
LEFT JOIN Lookup LAdd5
ON LAdd5.LookupID = STK.[Stock Additional 5]
LEFT JOIN Lookup LAdd6
ON LAdd6.LookupID = STK.[Stock Additional 6]
LEFT JOIN Lookup LAdd9
ON LAdd9.LookupID = STK.[Stock Additional 9]
LEFT JOIN Lookup LAdd10
ON LAdd10.LookupID = STK.[Stock Additional 10]) A
LEFT JOIN (SELECT
UserID
   ,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Consultant]
FROM Users) U
ON A.SalesRepID = U.UserID
LEFT JOIN (SELECT
LookupID
   ,Value
FROM Lookup
WHERE class = 'Divisions') LD
ON A.DivisionID = LD.LookupID
LEFT JOIN (SELECT
EntityID
   ,CASE
WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID)
ELSE Accountnum
END AS [AccountNum]
   ,Company
   ,SalesConsID
   ,AlternateCompanyID
FROM Entity) E
ON A.EntityID = E.EntityID
AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT
EntityID
   ,CASE
WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityID)
ELSE Accountnum
END AS [AccountNum]
   ,Company
   ,SalesConsID
FROM Entity) EH
ON E.AlternateCompanyID = EH.EntityID
AND ISNULL(A.useEC, 0) = 0
LEFT JOIN (SELECT
EntityContactID
   ,CASE
WHEN ISNULL(Accountnum, '') = '' THEN CONVERT(VARCHAR, EntityContactID)
ELSE Accountnum
END AS [AccountNum]
   ,ISNULL(Firstname, '') + ' ' + ISNULL(surname, '') AS [Contact]
FROM EntityContact) EC
ON A.Entityid = EC.EntityContactID
AND ISNULL(A.useEC, 0) = 1
LEFT JOIN (SELECT
lookupid
   ,value
FROM Lookup
WHERE class = 'salescons') ExtSal
ON E.SalesConsID = ExtSal.lookupid
LEFT JOIN Linklookup LLC
ON A.ContainerID = LLC.LinkLookupID
LEFT JOIN (SELECT
LookupID
   ,Value
FROM Lookup
WHERE class LIKE 'JournalType'
UNION ALL
SELECT
-1
   ,'ACCOUNTS RECEIVABLE'
UNION ALL
SELECT
-2
   ,'OUTPUT VAT CONTROL'
UNION ALL
SELECT
-3
   ,'COST OF SALES'
UNION ALL
SELECT
-4
   ,'INVENTORY'
UNION ALL
SELECT
-5
   ,'INPUT VAT CONTROL'
UNION ALL
SELECT
-6
   ,'BANK'
UNION ALL
SELECT
-8
   ,'FOREIGN EXCHANGE'
UNION ALL
SELECT
-9
   ,'ACCOUNTS PAYABLE'
UNION ALL
SELECT
-10
   ,'UN-RECEIVED INVENTORY'
UNION ALL
SELECT
-11
   ,'PREPAID EXPENSE'
UNION ALL
SELECT
-12
   ,'CAPITAL'
UNION ALL
SELECT
-13
   ,'INVENTORY EXPENSE'
UNION ALL
SELECT
-14
   ,'CAPITAL INPUT VAT CONTROL'
UNION ALL
SELECT
-15
   ,'CAPITAL OUTPUT VAT CONTROL'
UNION ALL
SELECT
-16
   ,'DISCOUNT ALLOWED'
UNION ALL
SELECT
-17
   ,'DISCOUNT RECEIVED'
UNION ALL
SELECT
-18
   ,'OPENING BALANCE') L
ON A.JournalID = L.LookupID
WHERE A.[Doc. Type] IN ('Supplier Invoice', 'Purchase Order')
AND A.DocID IS NOT NULL

GO