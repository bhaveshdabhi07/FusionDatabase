SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RESOURCE]
AS
SELECT StockID, StockCode as [Code], StockDescription as [Description],LT.Value as [Type], StockType as [TypeID], LST.Value as [SubType], SubTypeID, LJ.value as [GLCategory],
LLJ.value as [GLAccount],[Supplier],
'0' as [CostPrice], stk.ManufacureID as   SupplierID,
  '0%' as [Markup],
'0' as [SellingPrice], '0' as MinSellingPriceEx,SoldByToPurchasedByRatio,
Specifications as [Comments_Specifications],
Convert(VARCHAR, CAST(stk.DateCreated as DateTime),103) as [DateAdded],
Convert(VARCHAR, CAST(stk.DateModified as DateTime),103) as [DateModified],
Case when isnull(IsHidden,0) = 1 then 'Inactive' else '' END as [Inactive],
Weight as [TotalWeight],
'0' as [ForExMultiplier], '' as [Image]
FROM AccStock Stk
LEFT JOIN (Select EntityID, Company as [Supplier] FROM Entity) E
ON E.EntityID = stk.ManufacureID
Left Join (SELECT LookupID, Value From Lookup) LT
ON stk.StockType = LT.lookupid
Left Join (SELECT LinkLookupID, Value From LinkLookup) LST
ON STK.SubTypeID = LST.Linklookupid
Left Join (SELECT LookupID, Value From Lookup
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
                ) LJ
ON stk.JournalID = Lj.lookupid
Left Join (SELECT LinkLookupID, Value From LinkLookup) LLJ
ON stk.SubJournalID = Llj.Linklookupid

GO