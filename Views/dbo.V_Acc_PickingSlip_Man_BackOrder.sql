SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

create View [dbo].[V_Acc_PickingSlip_Man_BackOrder] as

--cv_Acc_PickingSlip_Man_BackOrder
SELECT
max(DD.LineID) as LineID,
DM.DocType [Doc. Type],
DM.DocNo AS [Doc. No.],
ISNULL(PSM.DocStatus, 'New') AS [Status],
DM.ClientPO AS [Client Order],
CASE
WHEN ISNULL(DM.Delivery, 0) = 0 THEN 'Collection'
ELSE 'Delivery'
END AS [Collect/Deliver],
E.accountnum AS [Client Acc.],
E.Company AS [Client],
U.[Sales Rep],
CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 111) AS [Due Date],
CASE
WHEN
Datediff(Hour, ISNULL(DM.DueDate, DM.DateCompleted), GetDate()) >= 48
AND  ((ISNULL([Qty In Container], 0)) - ((ISNULL(SO.QtyOnSO, 0)) ))  >= (sum(DD.Qty) - (ISNULL(DN.[QtyOnLinkedDN], 0)))
THEN
'Yes'
ELSE
''
END AS [Overdue],
STK.StockCode AS [Code],
STK.StockDescription AS [Description],
LL.Value AS [Container],
SB.BatchNumber AS [Batch],
CASE WHEN ISNULL(Inv.[QtyOnLinkedINV], 0) <> 0 then 'Yes' ELSE '' END AS [Partially Invoiced],
convert(varchar,CAST((isnull(DDD.[OriginQty],0.00)) - (ISNULL(DN.[QtyOnLinkedDN], 0.00)) as money)) AS [Qty To Pick] ,
convert(varchar,CAST((ISNULL([Qty In Container], 0.00)) - ((ISNULL(SO.QtyOnSO, 0.00)) ) as money)) AS [Available],
convert(varchar,CAST(isnull(SC.[Qty In Container],0.00) as money)) as [Qty In Container]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT sum(Qty) as [OriginQty], DocID, StockID, ContainerID, StockBatchID FROM DEBTOR_DETAIL GROUP BY  DocID, StockID, ContainerID, StockBatchID  ) DDD
  ON DD.DocID = DDD.DocID AND  DD.StockID = DDD.StockID  AND DD.ContainerID = DDD.ContainerID AND isnull(DD.StockBatchID,0) = isnull(DDD.StockBatchID,0)
LEFT JOIN (SELECT DocID, DocType, DateCompleted, DocNo, EntityID, SalesRepID, DueDate, DivisionID, Delivery, ClientPO FROM DEBTOR_MASTER) DM
  ON DD.DocID = DM.DocID
LEFT JOIN (SELECT * FROM AccStock) STK
  ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum, EntityID, Company FROM Entity) E
  ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
  ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM Lookup) LU
  ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup WHERE Class LIKE 'StockType') ST
  ON STK.StockType = ST.LookupID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockSubType') SST
  ON STK.SubTypeID = SST.LinkLookupID
LEFT JOIN (SELECT StockID, ContainerID, SUM(Qty * Ratio) AS [Qty In Container], StockBatchID FROM AccStockControl GROUP BY StockID, ContainerID, StockBatchID) SC
  ON STK.StockID = SC.StockID
  AND LL.LinkLookupID = SC.ContainerID
  AND ISNULL(DD.StockBatchID, 0) = ISNULL(SC.StockBatchID, 0)
LEFT JOIN ( SELECT  DDSO.StockID, DDSO.ContainerID, Sum(DDSO.Qty) - isnull(DN.Qty,0) as [QtyOnSo]--, isnull(DDSO.StockBatchID,0) as [StockBatchID]
FROM DEBTOR_DETAIL DDSO
LEFT JOIN (SELECT DOCID, DocType, DateCompleted, DocStatus, isnull(DueDate,DateCompleted) as [SODate] FROM DEBTOR_MASTER) DMSO
ON DDSO.DocID = DMSO.DocID
LEFT JOIN (SELECT StockID, ContainerID, Sum(DDi.Qty) as [Qty] --, isnull(StockBatchID,0) as [StockBatchID]
FROM DEBTOR_DETAIL DDi
LEFT JOIN (SELECT DOCID, DocType, DateCompleted, DocStatus FROM DEBTOR_MASTER) DMi
ON DDi.DocID = DMi.DocID
WHERE DMi.DocType in ('Dispatch Note')
AND isnull(DDi.ComponentOfLineID,0) = 0
GROUP BY StockID, ContainerID --,isnull(StockBatchID,0)
) DN
ON DDSO.StockID = DN.StockID AND DDSO.ContainerID = DN.ContainerID --AND isnull(DDSO.StockBatchID,0) = isnull(DN.StockBatchID,0)
WHERE DMSO.DocType in ('Sales Order', 'Quote')
AND DMSO.DocStatus in ( 'Accepted', 'Completed' )
AND isnull(DDSO.ComponentOfLineID,0) = 0
Group by DDSO.StockID, DDSO.ContainerID, DN.Qty -- ,DDSO.StockBatchID
) SO
ON DD.StockID = SO.StockID  AND DD.ContainerID = SO.ContainerID -- AND isnull(DD.StockBatchID,0) = isnull(SO.StockBatchID,0)
LEFT JOIN ( SELECT  DD.StockID, DD.ContainerID, Sum(CASE WHEN DM.DocType = 'Dispatch Note' THEN DD.Qty ELSE 0 END) as [QtyOnLinkedDN], DD.StockBatchID, isnull(DMI.PreviousDocID, DM.PreviousDocID) as [OriginDocID]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT DOCID, DocType, DateCompleted, DocStatus, PreviousDocID FROM DEBTOR_MASTER) DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType FROM DEBTOR_MASTER) DMI
ON DM.PreviousDocID = DMI.DocID
WHERE DM.DocType in ( 'Dispatch Note')
GROUP BY  DD.StockID, DD.ContainerID, DD.StockBatchID, isnull(DMI.PreviousDocID, DM.PreviousDocID)
) DN
ON DD.StockID = DN.StockID AND DD.ContainerID = DN.ContainerID AND isnull(DD.StockBatchID,0) = isnull(DN.StockBatchID,0) AND DD.DocID = isnull(DN.[OriginDocID],0)
LEFT JOIN ( SELECT  Sum(CASE WHEN DM.DocType = 'Invoice' THEN DD.Qty ELSE 0 END) as [QtyOnLinkedINV], isnull(DMI.PreviousDocID, DM.PreviousDocID) as [OriginDocID]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT DOCID, DocType, DateCompleted, DocStatus, PreviousDocID FROM DEBTOR_MASTER) DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType FROM DEBTOR_MASTER) DMI
ON DM.PreviousDocID = DMI.DocID
WHERE DM.DocType in ( 'Dispatch Note','Invoice')
GROUP BY   isnull(DMI.PreviousDocID, DM.PreviousDocID)
) Inv
ON  DD.DocID = isnull(Inv.[OriginDocID],0)
LEFT JOIN (SELECT StockBatchID, BatchNumber FROM AccStockBatch) SB
ON ISNULL(SC.StockBatchID, 0) = SB.StockBatchID
LEFT JOIN (SELECT DISTINCT DocID, OriginDocType, OriginDocID, OriginLineID, Cancelled FROM PICKING_SLIP_DETAIL) PSD
  ON DM.DocType = PSD.OriginDocType
  AND DD.DocID = PSD.OriginDocID
  AND DD.LineID = PSD.OriginLineID
LEFT JOIN (SELECT DISTINCT DocID, DocStatus FROM PICKING_SLIP_MASTER) PSM
  ON PSD.DocID = PSM.DocID
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LD
  ON ISNULL(DD.DivisionID, DM.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID, ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [Sales Rep] FROM Users) U
  ON DM.SalesRepID = U.UserID
WHERE DM.DocType = 'Sales Order'
AND ISNULL(STK.IsTangible, 0) = 1
AND ISNULL(DD.ComponentOfLineID, 0) = 0
AND ISNULL(STK.IsHidden, 0) = 0
GROUP BY DM.DocType, DM.DocNo,DM.ClientPO,E.AccountNum,E.Company, ISNULL(DM.DueDate, DM.DateCompleted),Stk.StockCode,STK.StockDescription,LL.Value,
SB.BatchNumber,SC.[Qty In Container] ,U.[Sales Rep],PSM.DocStatus  ,DM.Delivery, DDD.[OriginQty], SO.QtyOnSo,DN.[QtyOnLinkedDN],
Inv.QtyOnLinkedINV
HAVING sum(DDD.[OriginQty]) > (ISNULL(DN.[QtyOnLinkedDN], 0))

GO