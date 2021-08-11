SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE Proc [dbo].[DailyStockControl_Report]
@SDate datetime

as

SET NOCOUNT ON;

DECLARE @Date as Datetime
SET @Date =  @SDate
SELECT 
Convert(varchar,STK.StockID) + '##' + Convert(varchar,isnull(SB.StockBatchID,0))  as [ID], 
ST.Value as [Type],
SST.Value as [Sub Type],
--LL.Value as [Container],
STK.StockCode as [Code], 
STK.StockDescription as [Description],
SB.BatchNumber as [Batch No.],
STK.Barcode,
LU.Value as [Unit],
dbo.fnFormatNumber(sum(isnull([Qty In Container],0) * Isnull(STK.Weight,0) / 1000)) as [Total Weight (KG)] ,
STK.MinReOrderAmt as [Min Re-Order Amt],
(sum(isnull(SO.Qty,0)) - sum(isnull(DN.Qty,0)))  as [On S.O.],
(sum(isnull(MC.Qty,0))) as [For Manufacturing],
(sum(isnull([Qty In Container],0))) as [Qty In Containers],
((sum(isnull(PO.Qty,0)) - sum(isnull(GRN.Qty,0))) * SoldByToPurchasedByRatio)  as [On P.O.],
(sum(isnull(MO.Qty,0))) as [Being Manufactured],
(isnull(STK.Fulfillment,0)) as [Fulfillment],
(
sum(isnull([Qty In Container],0)) --In Container
-
(sum(isnull(SO.Qty,0)) - sum(isnull(DN.Qty,0))) --On S.O. & Required
-
sum( isnull(MC.Qty,0) )  --For Manufacturing 
)as [Available],
STK.LeadTime as [Lead Time (Hrs)],
(
isnull(STK.Fulfillment,0) --Fulfillment
-
sum(isnull(MO.Qty,0)) --Being Manufactured
- 
((sum(isnull(PO.Qty,0)) - sum(isnull(GRN.Qty,0))) * SoldByToPurchasedByRatio ) --On P.O.
-
(
    sum(isnull([Qty In Container],0)) --In Container
    -
    (sum(isnull(SO.Qty,0)) - sum(isnull(DN.Qty,0))) --On S.O. & Required
    -
    sum(isnull(MC.Qty,0)) --For Manufacturing 
)) as [Recommended]
FROM  AccStock STK
CROSS JOIN (SELECT * FROM LinkLookup where class like 'StockContainer') LL
LEFT JOIN Lookup Div 
ON LL.LinkedTo = Div.LookupID
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup where class like 'StockType') ST
ON STK.StockType= ST.Lookupid
LEFT JOIN (SELECT * FROM LinkLookup where class like 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupid
LEFT JOIN (SELECT StockID,ContainerID, sum(Qty * Ratio) as [Qty In Container],StockBatchID FROM AccStockControl WHERE AdjustDate <= @Date  Group by StockID,ContainerID,StockBatchID) SC
ON STK.StockID = SC.StockID AND LL.LinkLookupID = SC.ContainerID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty], StockBatchID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON DD.ComponentOfLineID = DDM.LineID
            WHERE DM.DocType in ('Sales Order', 'Quote')
            AND DM.DateCompleted <= @Date
            Group by StockID, ContainerID ,StockBatchID) SO
ON STK.StockID = SO.StockID AND LL.LinkLookupID = SO.ContainerID    AND SC.StockBatchID = SO.StockBatchID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty],StockBatchID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON isnull(DD.ComponentOfLineID,0) = DDM.LineID
            WHERE DM.DocType = 'Dispatch Note'
            AND DM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) DN
ON STK.StockID = DN.StockID AND LL.LinkLookupID = DN.ContainerID   AND SC.StockBatchID = DN.StockBatchID 
LEFT JOIN (SELECT StockID, ContainerID, Sum(Qty) as [Qty],StockBatchID FROM CREDITOR_DETAIL CD
            LEFT JOIN (SELECT DOCID, DocType,DateCompleted FROM CREDITOR_MASTER where DocStatus <> 'Rejected') CM
            ON CD.DocID = CM.DocID
            WHERE CM.DocType = 'Purchase Order'
            AND CM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) PO
ON STK.StockID = PO.StockID AND LL.LinkLookupID = PO.ContainerID    AND SC.StockBatchID = PO.StockBatchID
LEFT JOIN (SELECT StockID, ContainerID, Sum(Qty) as [Qty],StockBatchID FROM CREDITOR_DETAIL CD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM CREDITOR_MASTER where DocStatus <> 'Rejected') CM
            ON CD.DocID = CM.DocID
            WHERE CM.DocType = 'Goods Received Note'
            AND CM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) GRN
ON STK.StockID = GRN.StockID AND LL.LinkLookupID = GRN.ContainerID  AND GRN.StockBatchID = SC.StockBatchID
LEFT JOIN (SELECT MD.StockID, MD.ContainerID, Sum(MD.Qty) as [Qty],MM.RaisedByDocType,StockBatchID FROM AccMANUFACTURE_DETAIL MD
            LEFT JOIN (SELECT DocID, IsComplete,RaisedByDocType ,DateCompleted FROM AccMANUFACTURE) MM
            ON MD.DocID = MM.DocID
            WHERE isnull(MM.IsComplete,0) = 0 
            AND MM.DateCompleted <= @Date
            AND MM.RaisedByDocType <> 'Sales Order'
            Group by MD.StockID, MD.ContainerID,MM.RaisedByDocType,StockBatchID) MC
ON STK.StockID = MC.StockID AND LL.LinkLookupID = MC.ContainerID AND MC.StockBatchID = SC.StockBatchID
LEFT JOIN (SELECT MO.StockID, MO.ContainerID, sum(MO.Qty) as [Qty],StockBatchID FROM AccMANUFACTURE_Output MO
            LEFT JOIN (SELECT DocID, IsComplete,RaisedByDocType FROM AccMANUFACTURE) MM
            ON MO.DocID = MM.DocID
            WHERE isnull(MM.IsComplete,0) = 0 
            Group by MO.StockID, MO.ContainerID,StockBatchID) MO
ON STK.StockID = MO.StockID AND LL.LinkLookupID = MO.ContainerID AND MO.StockBatchID = SC.StockBatchID
/*LEFT JOIN (SELECT StockID, DivisionID, PriceCategoryID, max( CostPriceEx) as [CostPriceEx], max(SellingPriceEx) as [SellingPriceEx] FROM AccStockPrice WHERE @Date between ValidFrom AND ValidTo GROUP BY  StockID, DivisionID, PriceCategoryID) ASP
ON STK.StockID = ASP.StockID AND  ASP.DivisionID = LL.LinkedTo */
LEFT JOIN (SELECT * FROM AccStockBatch) SB
ON isnull(SC.StockBatchID,0) = SB.StockBatchID

--{where}

GROUP BY STK.StockId, ST.Value, SST.Value, STK.StockCode, STK.StockDescription, STK.Barcode,LU.Value,SoldByToPurchasedByRatio, STK.Fulfillment, STK.LeadTime,STK.MinReOrderAmt,SB.BatchNumber, SB.StockBatchID
--{having}
ORDER BY StockCode --, LL.Value
GO