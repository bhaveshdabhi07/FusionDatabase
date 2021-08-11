SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_AccStockfind_CostEstimates]
AS
select  
convert(varchar,STK.Stockid) + '##' + convert(varchar,C.LinkLookupID) as ID,  
[Stock Type] as [StockType],[StockType] as [StockTypeID],ll.Value as [SubStockType], ll.linklookupid as [SubStockTypeID],
STK.StockCode as [Code],
STK.StockDescription as [Description],  
stkP.sellingpriceex as [SellingPriceExcl],
isnull(qty,0) as [InContainer],
C.Value as [Container], C.LinkLookupID as [ContainerID],
LJ.Value as [GLCategory], STKP.costPriceEx [UnitCost], STKP.Markup [MarkupPercent], null [DiscountPercent], STKP.DivisionID
from AccStock STK  
left join AccStockPrice STKP on STK .StockID = STKP .StockId 
left join (select lookupid, value as [Stock Type] from lookup) l on l.lookupid = STK.stocktype  
left join (select linklookupid,linkedto, value from linklookup) ll on ll.linklookupid = STK.subtypeid  
Cross JOIN (SELECT LinkLookupID, Value FROM LinkLookup where Class like 'StockContainer') C  
LEFT JOIN
(SELECT StockID, round(Sum(qty * Ratio),4) as [Qty],ContainerID
FROM ACCStockControl Group by StockID,Containerid) SC  ON STK.StockID = Sc.StockID and C.LinkLookupID = SC.ContainerID  
LEFT JOIN (SELECT LookupID, Value FROM Lookup where class like 'JournalType') LJ  ON STK.JournalID = LJ.lookupid  
where   (isnull(stk.isHidden,0) =0)

GO