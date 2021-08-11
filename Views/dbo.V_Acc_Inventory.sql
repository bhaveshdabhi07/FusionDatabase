SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE View [dbo].[V_Acc_Inventory] as 

SELECT 
	STK.StockID, 
	StockCode as [Code], 
	StockDescription as [Description],
	LSG.Value as [SalesGroup],
	LT.Value as [Type],
	LST.Value as [SubType], 
	LJ.value as [GLCategory],
	LLJ.value as [GLAccount],
	Specifications as [CommentsSpecifications],
	--dbo.fnFormatNumber(isnull(CostPriceEx,0)) as [Bulk Cost Price Ex.],
	STK.SoldByToPurchasedByRatio as [Ratio],
	stk.ReOrderLevel as [ReOrderLevel],
	ISNULL(STK.Fulfillment,0) as [Fulfillment],
	--dbo.fnFormatNumber(isnull(SellingPriceEx,0)) as [Selling Price Ex.],
	Convert(VARCHAR, CAST(stk.DateCreated as DateTime),111) as [DateAdded],
	Convert(VARCHAR, CAST(stk.DateModified as DateTime),111) as [DateModified],
	U.[Modified By] as [ModifiedBy],
	Case when isnull(IsHidden,0) = 1 then 'Inactive' else '' END as [Inactive],
	Weight as [TotalWeight]
FROM AccStock Stk
Left Join (SELECT LookupID, Value From Lookup) LT
ON stk.StockType = LT.lookupid
LEFT JOIN (SELECT LookupID, Value From Lookup) LSG
ON Stk.SalesGroup = LSG.LookupID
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
	) LJ
ON stk.JournalID = Lj.lookupid
Left Join (SELECT LinkLookupID, Value From LinkLookup) LLJ
ON stk.SubJournalID = Llj.Linklookupid
LEFT JOIN (SELECT UserID, isnull(firstname,'') +  ' ' + isnull(Surname,'') AS [Modified By] FROM users) U
ON STK.ModifiedBy= U.UserId
 
 

GO