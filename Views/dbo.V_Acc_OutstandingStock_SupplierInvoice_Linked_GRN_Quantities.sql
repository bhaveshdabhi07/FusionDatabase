SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

create View [dbo].[V_Acc_OutstandingStock_SupplierInvoice_Linked_GRN_Quantities] as

SELECT
MAX(A.LineID) AS [LineID],
A.StockCode AS [Code],
A.StockDescription AS [Description],
A.Barcode AS [Barcode],
MAX(A.Comments) AS [Comments],
[A].[Into Container],
A.Company AS [Supplier],
A.DocNo AS [Doc No.],
MAX(A.Ref) AS [Ref],
CONVERT(VARCHAR, MIN(A.DateCompleted), 111) AS [Document Date],
CONVERT(VARCHAR, MAX(A.DeliveryDate), 111) AS [Delivery Date],
[A].[Unit],
SUM([A].[Qty Expected]) AS [Qty Expected],
SUM([A].[Received]) AS [Received],
SUM([A].[Qty Expected]) - SUM([A].[Received]) AS [Discrepency],
'' AS [Receiving]
FROM
(
SELECT
DD.LineID,
DD.StockCode,
DD.StockDescription,
DD.Comments,
E.Company,
CASE WHEN DM.DocType = 'Supplier Invoice' THEN DM.DocNo ELSE ISNULL(CM.DocNo, DM.DocNo) END AS [DocNo],  
DM.DateCompleted,
DM.DeliveryDate,
LP.Value AS [Unit],
CASE WHEN DM.DocType = 'Supplier Invoice' THEN DD.Qty ELSE 0 END AS [Qty Expected],
CASE WHEN DM.DocType IN ('Goods Received Note', 'Supplier Credit Note') THEN SC.Qty * SC.Ratio ELSE 0 END AS [Received],
ISNULL(DD.DivisionID, DM.DivisionID) AS [DivisionID],
LL.Value AS [Into Container],
DD.ContainerID,
CASE WHEN DM.DocType = 'Supplier Invoice' THEN DM.ClientPO ELSE ISNULL(CM.ClientPO, DM.ClientPO) END AS [Ref],
DM.DocType,
DM.PreviousDocID,
STK.Barcode
FROM CREDITOR_DETAIL DD
LEFT JOIN (SELECT DocID, DocType, DocNo, EntityID, DateCompleted, DeliveryDate, DivisionID, PreviousDocID, ClientPO FROM CREDITOR_MASTER )DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT LineID, DocID, DocType, Qty, Ratio, StockID FROM AccStockControl) SC
ON DD.LineID = SC.LineID AND DD.DocID = SC.DocID AND DM.DocType = SC.DocType AND DD.StockID = SC.StockID
LEFT JOIN (SELECT DocID, DocNo, DocType, ClientPO, PreviousDocID FROM CREDITOR_MASTER WHERE DocType = 'Supplier Invoice') CM
ON DM.PreviousDocID = CM.DocID OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID) OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID))
LEFT JOIN (SELECT StockID, IsTangible, PurchasedBy, Barcode FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN Lookup LP
ON STK.PurchasedBy = LP.LookupID
LEFT JOIN (SELECT EntityID, Company FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN LinkLookup LL
ON DD.ContainerID = LL.LinkLookupID
WHERE DM.DocType IN ('Supplier Invoice', 'Goods Received Note', 'Supplier Credit Note')
AND STK.IsTangible = 1
) A
WHERE ((CASE WHEN A.DocType = 'Goods Received Note' AND isnull(A.PreviousDocID,0) = 0 THEN 1 ELSE 0 END) = 0)

GROUP BY A.StockCode, A.StockDescription, A.Company, A.Unit, A.DocNo, A.[Into Container], A.[Barcode]
HAVING ROUND(SUM([A].[Qty Expected]), 2) - ROUND(SUM([A].[Received]), 2) <> 0

GO