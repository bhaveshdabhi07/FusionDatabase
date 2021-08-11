SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create FUNCTION [dbo].[fn_InlayQTY](@Date  datetime,@Code int)
	RETURNS VARCHAR(8000)
AS 
BEGIN 

DECLARE @Value VARCHAR(255)
DECLARE @Line Cursor
DECLARE @Return VARCHAR(8000)



SET @Line = CURSOR FAST_FORWARD FOR
Select [Available]

from

(

SELECT DISTINCT
--Convert(varchar,STK.StockID) + '#' + Convert(varchar,isnull(LL.LinkLookupid,0)) +'#' + convert(varchar,isnull(SB.StockBatchID,0))  as [ID], 
--ST.Value as [Type],
--SST.Value as [Sub Type],
--LL.Value as [Container],
 STK.StockID  as [Code], 
STK.StockDescription as [Description],
--SB.BatchNumber as [Batch No.],
--LU.Value as [Unit],
dbo.fnFormatNumber(sum(isnull(SO.Qty,0) - isnull(DN.Qty,0)))  as [On S.O.],
--dbo.fnFormatNumber(isnull(MC.Qty,0)) as [For Manufacturing], 
--dbo.fnFormatNumber(isnull([Qty In Container],0)) as [Qty In Container],
dbo.fnFormatNumber(sum((isnull(PO.Qty,0) - isnull(GRN.Qty,0)) * SoldByToPurchasedByRatio))  as [On P.O.],
--dbo.fnFormatNumber(isnull(MO.Qty,0)) as [Being Manufactured],
--dbo.fnFormatNumber(isnull(STK.Fulfillment,0)) as [Fulfillment],
dbo.fnFormatNumber(sum(
isnull([Qty In Container],0) --In Container
-
(isnull(SO.Qty,0) - isnull(DN.Qty,0)) --On S.O. & Required
-
 isnull(MC.Qty,0) --For Manufacturing 
))as [Available]
--STK.LeadTime as [Lead Time (Hrs)],
--dbo.fnFormatNumber(
--isnull(STK.Fulfillment,0) --Fulfillment
---
--isnull(MO.Qty,0) --Being Manufactured
--- 
--((isnull(PO.Qty,0) - isnull(GRN.Qty,0)) * SoldByToPurchasedByRatio ) --On P.O.
---
--(
--    isnull([Qty In Container],0) --In Container
--    -
--    (isnull(SO.Qty,0) - isnull(DN.Qty,0)) --On S.O. & Required
--    -
--     isnull(MC.Qty,0)  --For Manufacturing 
--)) as [Recommended]
FROM  AccStock STK
CROSS JOIN (SELECT * FROM LinkLookup where class like 'StockContainer') LL
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup where class like 'StockType') ST
ON STK.StockType= ST.Lookupid
LEFT JOIN (SELECT * FROM LinkLookup where class like 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupid
LEFT JOIN (SELECT StockID,ContainerID, sum(Qty * Ratio) as [Qty In Container], StockBatchID FROM AccStockControl WHERE AdjustDate <= @Date  Group by StockID,ContainerID,StockBatchID) SC
ON STK.StockID = SC.StockID AND LL.LinkLookupID = SC.ContainerID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty],StockBatchID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted FROM DEBTOR_MASTER where DocStatus = 'Accepted') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON DD.ComponentOfLineID = DDM.LineID
            WHERE DM.DocType in ('Sales Order','Quote')
            AND DM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) SO
ON STK.StockID = SO.StockID AND LL.LinkLookupID = SO.ContainerID  AND isnull(SC.StockBatchID,0) = isnull(SO.StockBatchID,0)
LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [Qty],StockBatchID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted,PreviousDocID FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT DocID, DocType, PreviousDocID FROM DEBTOR_MASTER) DMi
            ON DM.PreviousDocID = DMi.DocID
            LEFT JOIN (SELECT DocID, DocType, PreviousDocID FROM DEBTOR_MASTER) DMii
            ON DMi.PreviousDocID = DMii.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL /*DEBTOR_DETAIL*/) DDM
            ON isnull(DD.ComponentOfLineID,0) = DDM.LineID
            WHERE DM.DocType = 'Dispatch Note'
            AND DM.PreviousDocID is not null
            AND (DMi.Doctype = 'Sales Order' OR DMii.DocType = 'Sales Order')
            AND DM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) DN
ON STK.StockID = DN.StockID AND LL.LinkLookupID = DN.ContainerID AND isnull(SC.StockBatchID,0) = isnull(DN.StockBatchID,0)
LEFT JOIN (SELECT StockID, ContainerID, Sum(Qty) as [Qty],StockBatchID FROM CREDITOR_DETAIL CD
            LEFT JOIN (SELECT DOCID, DocType,DateCompleted FROM CREDITOR_MASTER where DocStatus = 'Completed') CM
            ON CD.DocID = CM.DocID
            WHERE CM.DocType = 'Purchase Order'
            AND CM.DateCompleted <= @Date
            Group by StockID, ContainerID,StockBatchID ) PO
ON STK.StockID = PO.StockID AND LL.LinkLookupID = PO.ContainerID AND isnull(SC.StockBatchID,0) = isnull(PO.StockBatchID,0)
LEFT JOIN (SELECT StockID, ContainerID, Sum(Qty) as [Qty],StockBatchID FROM CREDITOR_DETAIL CD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted, PreviousDocID FROM CREDITOR_MASTER where DocStatus <> 'Rejected') CM
            ON CD.DocID = CM.DocID
            WHERE CM.DocType = 'Goods Received Note'
            AND CM.DateCompleted <= @Date
            AND PreviousDocID is not null
            Group by StockID, ContainerID,StockBatchID ) GRN
ON STK.StockID = GRN.StockID AND LL.LinkLookupID = GRN.ContainerID  AND isnull(SC.StockBatchID,0) = isnull(GRN.StockBatchID,0)
LEFT JOIN (SELECT MD.StockID, MD.ContainerID, Sum(MD.Qty) as [Qty],StockBatchID FROM AccMANUFACTURE_DETAIL MD
            LEFT JOIN (SELECT DocID, IsComplete,RaisedByDocType ,DateCompleted FROM AccMANUFACTURE) MM
            ON MD.DocID = MM.DocID
            WHERE isnull(MM.IsComplete,0) = 0 
            AND MM.DateCompleted <= @Date 
             and RaisedByDocType <> 'Sales Order'
            Group by MD.StockID, MD.ContainerID,StockBatchID) MC
ON STK.StockID = MC.StockID AND LL.LinkLookupID = MC.ContainerID AND isnull(SC.StockBatchID,0) = isnull(MC.StockBatchID,0)
LEFT JOIN (SELECT MO.StockID, MO.ContainerID, sum(MO.Qty) as [Qty],StockBatchID FROM AccMANUFACTURE_Output MO
            LEFT JOIN (SELECT DocID, IsComplete,RaisedByDocType FROM AccMANUFACTURE) MM
            ON MO.DocID = MM.DocID
            WHERE isnull(MM.IsComplete,0) = 0 
            Group by MO.StockID, MO.ContainerID,StockBatchID) MO
ON STK.StockID = MO.StockID AND LL.LinkLookupID = MO.ContainerID  AND isnull(SC.StockBatchID,0) = isnull(MO.StockBatchID,0)
LEFT JOIN (SELECT StockID, DivisionID, PriceCategoryID, max( CostPriceEx) as [CostPriceEx], max(SellingPriceEx) as [SellingPriceEx] FROM AccStockPrice WHERE @Date between ValidFrom AND ValidTo GROUP BY  StockID, DivisionID, PriceCategoryID) ASP
ON STK.StockID = ASP.StockID AND  ASP.DivisionID = LL.LinkedTo
LEFT JOIN (SELECT * FROM AccStockBatch) SB
ON isnull(SC.StockBatchID,0) = SB.StockBatchID
 WHERE  (SC.Containerid is not null )  AND  (isnull(Stk.IsTangible,0) = 1)  
group by STK.StockID , 
STK.StockDescription 
--ORDER BY StockCode, LL.Value
)P
where P.Code=@Code
SET @Return = ''

OPEN @Line
FETCH NEXT FROM @Line INTO @Value

WHILE @@FETCH_STATUS = 0
BEGIN 
	Set @Return = @Return + @Value + ', '
	FETCH NEXT FROM @Line INTO @Value
END
CLOSE @Line
DEALLOCATE @Line

IF @Return <> ''
BEGIN
	SET @Return =  LEFT(@Return, Len(@Return) - 1)
END
ELSE
BEGIN
	SET @Return = ''
END 

RETURN @Return

END
GO