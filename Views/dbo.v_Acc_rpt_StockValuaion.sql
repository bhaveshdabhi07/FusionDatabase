SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[v_Acc_rpt_StockValuaion] as


select
[Type],
[CODE],
[DESCRIPTION],
[Bulk Cost Price],
[TOTAL IN STORES],
[TOTAL VALUE],
[YEAR],
[MONTH]
From 
(

SELECT
ISNULL(TK.Value,'') as [Type],
STK.StockCode as [CODE],
STK.StockDescription as [DESCRIPTION],
--sum(isnull(SCV.AdjustQty,0)* isnull(SC.Ratio,0))  as [Bulk Cost Price],
convert(Numeric(18,2),cast(isnull(SC.UnitPurchasePriceEx,0) as money),1) as [Bulk Cost Price],
isnull(SC.QTY,0) as [TOTAL IN STORES],
convert(Numeric(18,2),cast(sum(isnull(SCV.AdjustQty,0) * isnull(SCV.LastUnitPrice,0) + isnull(SCV.AdjustQty,0) * isnull(SCV.CalculatedUnitCost,0)) as money),1) as [TOTAL VALUE],
DATENAME(yyyy, SCV.AdjustDate) AS [YEAR],
DATENAME(Month, SCV.AdjustDate) AS [MONTH]
FROM AccStockControl SC
LEFT JOIN (SELECT StockID, StockCode, StockDescription, SoldBy, JournalID, StockType FROM AccStock) STK
    ON SC.StockID = STK.StockID
LEFT JOIN (SELECT * FROM Lookup) LSB
    ON STK.SoldBy = LSB.LookupID
LEFT JOIN (SELECT * FROM LinkLookup )LL
    ON SC.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
    ON SC.StockControlID = SCV.StockControlID
LEFT JOIN (SELECT * FROM AccStockControlValuation ) SCV2
    ON SC.StockControlID = SCV2.StockControlID
LEFT JOIN (SELECT LookupID, Value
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
        ) L
    ON STK.JournalID = L.LookupID
    Left Join Lookup TK on TK.LookupID = STK.StockType
GROUP BY LL.Value, STK.StockCode, STK.StockDescription, LSB.Value,SCV.StockValuationMethod,L.Value,SC.QTY,SCV.AdjustDate,TK.Value
,SC.UnitPurchasePriceEx

)A

union All

select
  'GRAND TOTAL',
null ,
null ,
null ,
null ,
[TOTAL VALUE],
null ,
null
From 
(

SELECT
'' as [Type],
null as [CODE],
null as [DESCRIPTION],
null as [Bulk Cost Price],
null as [TOTAL IN STORES],
convert(Numeric(18,2),cast(sum(isnull(SCV.AdjustQty,0) * isnull(SCV.LastUnitPrice,0) + isnull(SCV.AdjustQty,0) * isnull(SCV.CalculatedUnitCost,0)) as money),1) as [TOTAL VALUE],
null as [YEAR],
null as [MONTH]
FROM AccStockControl SC
LEFT JOIN (SELECT StockID, StockCode, StockDescription, SoldBy, JournalID, StockType FROM AccStock) STK
    ON SC.StockID = STK.StockID
LEFT JOIN (SELECT * FROM Lookup) LSB
    ON STK.SoldBy = LSB.LookupID
LEFT JOIN (SELECT * FROM LinkLookup )LL
    ON SC.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
    ON SC.StockControlID = SCV.StockControlID
LEFT JOIN (SELECT * FROM AccStockControlValuation ) SCV2
    ON SC.StockControlID = SCV2.StockControlID
LEFT JOIN (SELECT LookupID, Value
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
        ) L
    ON STK.JournalID = L.LookupID
    Left Join Lookup TK on TK.LookupID = STK.StockType
--GROUP BY SCV.AdjustDate

)A

GO