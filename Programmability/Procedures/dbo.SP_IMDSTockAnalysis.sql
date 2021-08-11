SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Proc [dbo].[SP_IMDSTockAnalysis] 
(
@Date as Datetime
)
as


Select
[Inlay Level],
[P & D]
,Description as Detail
,[Couple No]
,Artist
,Title
,Available as [On Hand]
,[On S.O.]
,[On P.O.]
,MTD  
,SS1  
,SS2
,Qty as [All Time]
, PPD
,'N/A' as [Price Point]
,BarCode
,[Release Date]
,'N/A' Dept
,[dbo].[fn_InlayQTY](getdate(),[Inlay Level]) as [Inlay Level]
,Cast (isnull((Select top 1 isnull(Cast(SellingPriceEx as float),0.00) from AccstockPrice where StockID=[Inlay Level] and isnull(StockID,0)<>0 ),0)as float) as [Inlay Cost]
,[Format]
,'' [Format Cost]
,'' [Total Cost]
,[Shelf No]
from 
(

Select * from
(
SELECT 
    A.StockCode as [Codes], 
    --A.StockDescription as [Description],
    ST.Value as [Stock Type],
    --LL.Value as [Sub Type],
    --Currency, convert(varchar,avg([R.O.E.]),1) as [Avg. R.O.E], 
    sum([QTY]) as [Qty]
    --dbo.fnFormatNumber(sum([Total Ex. VAT])) as [Total Ex. VAT], 
    --dbo.fnFormatNumber(sum([Total VAT])) as [Total VAT],
    --dbo.fnFormatNumber(sum([Total Incl. VAT])) as [Total Incl. VAT],
    --dbo.fnFormatNumber(sum([Est. Cost])) as [Est. Cost],
    --dbo.fnFormatNumber(sum([Profit])) as [Profit],
    --dbo.fnFormatNumber(sum(CASE [Est. Cost] WHEN 0 THEN 0 ELSE [Profit] / [Est. Cost] END * 100)) as [Margin %],
    --dbo.fnFormatNumber(sum(
    --    CASE [Total Ex. VAT] WHEN 0 THEN 0 ELSE 
    --    (CASE [Est. Cost] WHEN 0 THEN 0 ELSE ([Total Ex. VAT] - [Est. Cost]) / [Total Ex. VAT] END * 100) 
    --    END)) as [GP]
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
    DM.Currency,cast(DM.ROE as money) as [R.O.E.],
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
                (PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (isnull(HandlingFeePerc,0) /100 + 1)) as [Total Ex. VAT],
                 (PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (isnull(HandlingFeePerc,0) /100 + 1) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
                 Cast((isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
                 (PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
                 FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 ) DD
    ON DM.DocID = DD.Docid
    LEFT JOIN (SELECT MAX(StockID) as [StockID], DocID, StockDescription FROM DEBTOR_DETAIL where  stockid = -5 group by docid, stockdescription ) SD
    ON DM.DocID = SD.DocID
    LEFT JOIN (SELECT ProjectID, ProjectName From Projects) P
    ON DM.ProjectID = P.ProjectID
        

) A
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Users) U
    On A.SalesRepID = U.UserID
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
LEFT JOIN LinkLookup LL ON LL.LinkLookupID = STK.SubTypeID AND LL.LinkedTo = ST.LookupID
WHERE  ([Doc. Type] = 'Invoice')   AND  (DocID is not null)  
GROUP BY  A.StockCode,ST.Value--,LL.Value,A.Currency
)D

Left Join 
(
Select * from
(

SELECT DISTINCT
--Convert(varchar,STK.StockID) + '#' + Convert(varchar,isnull(LL.LinkLookupid,0)) +'#' + convert(varchar,isnull(SB.StockBatchID,0))  as [ID], 
--ST.Value as [Type],
--SST.Value as [Sub Type],
--LL.Value as [Container],
STK.StockCode as [Code], 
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
group by STK.StockCode , 
STK.StockDescription 
--ORDER BY StockCode, LL.Value
)P) J on isnull(J.Code,'')=isnull(D.Codes,'')
Left Join 

(
Select Distinct
isnull(LS.Value,'') as  [P & D]
,S.StockCode
,BarCode
,isnull(S.Additional1,S.StockCode) as [Couple No]
,Additional3 as Artist
,Additional4 as Title
,isnull(LF.Value,'') as  [Format]
,convert(Varchar,isnull(S.Additionaldate,'19000101'),103) as [Release Date]
,isnull(P.SellingPriceEx,0.00) as [PPD]
,[dbo].[fn_StockInlay](S.StockID) as [Inlay Level]
,[dbo].[fn_SalesPeriod](@Date,S.StockID) as MTD
,[dbo].[fn_SalesPeriod](DATEADD(mm, DATEDIFF(mm, 0, @Date) - 1, 0),S.StockID) as [SS1]
,[dbo].[fn_SalesPeriod](DATEADD(mm, DATEDIFF(mm, 0, @Date) - 2, 0),S.StockID)  as [SS2]
,S.DefaultBinName as [Shelf No]
From AccStock S
Left Join AccstockPrice P on P.StockID=S.StockID
left Join Lookup LS on LS.class like 'ResourceSource' and S.ResourceSource=LS.Lookupid
left Join Lookup LF on LF.Class LIKE 'STKAdditional5' and S.Additional5=LF.LookupID
) Z on Z.StockCode=J.code
where isnull(Z.StockCode,'')<>''
)DT
GO