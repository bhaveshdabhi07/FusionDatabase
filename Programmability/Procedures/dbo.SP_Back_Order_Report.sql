SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Back_Order_Report] (@CompanyName VARCHAR(1000), @StockCode VARCHAR(1000), @StockDescription VARCHAR(1000),@UserID INT, @Search VARCHAR(1000) = null)
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/10/30
Last modified by  :     Bhavesh Dabhi
Last modified     :     2021/01/18
Comments		  :		Added new filter for common search for mobile app

***************************************************************************/

--TEST VARS
--DECLARE @CompanyName VARCHAR(1000)
--DECLARE @StockCode VARCHAR(1000)
--DECLARE @StockDescription VARCHAR(1000)

--SET @CompanyName = ''
--SET @StockCode = ''
--SET @StockDescription = ''

DECLARE @UserStockTypes VARCHAR(1000) = (SELECT TOP 1 ISNULL(Producttypes,'') FROM USers WHERE UserID = @UserID)

--funcions from the PS man to maintain data before searching
--Make sure any stock items that were made inactive get cleared from back-orders etc.
UPDATE PICKING_SLIP_DETAIL SET Cancelled = 1, CancelledDate = stk.DateModified, CancelledByUserID = stk.ModifiedBy  
FROM PICKING_SLIP_DETAIL PSD
LEFT JOIN PICKING_SLIP_MASTER PSM
ON PSD.DocID = PSM.DocID
LEFT JOIN DEBTOR_DETAIL DD
ON PSD.OriginDocType in ('Invoice', 'Sales Order')  AND PSD.OriginLineID = DD.LineID
LEFT JOIN AccStock STK
ON DD.Stockid = STK.StockID
WHERE PSM.DocStatus = 'Back Order' and isnull(Cancelled ,0) = 0 and STK.ishidden = 1 AND isnull(PSD.QtyPicked,0) < DD.Qty

--Zero out the quantity of ALL cancelled sales order line items (to make stock available again). If partially picked, then set the sales order line qty to the picked amount.
UPDATE DEBTOR_DETAIL SET Comments = 'CANCELLED ' + convert(varchar, Qty), QTY = isnull(PSD.QtyPicked,0)
FROM DEBTOR_DETAIL DD
LEFT JOIN PICKING_SLIP_DETAIL PSD
ON DD.LineID = PSD.OriginLineID and PSD.OriginDocType in ('Invoice', 'Sales Order')
where PSD.Cancelled = 1 And DD.QTY <> isnull(PSD.QtyPicked,0)





-- STEP 1 : Populate a temporary table with all Sales Order and Dispatch quantities to calculate which orders have stock available
IF OBJECT_ID('tempdb..#OnSalesOrder') IS NOT NULL DROP TABLE #OnSalesOrder
CREATE Table #OnSalesOrder
(
[SalesOrderDocID] Bigint,
[StockID] bigint,
[ContainerID] int,
[SalesOrderQtyOutstanding] float
)

CREATE NONCLUSTERED INDEX [IX_PickingDoc] ON #OnSalesOrder ([SalesOrderDocID] ASC)
CREATE NONCLUSTERED INDEX [IX_PickingStock] ON #OnSalesOrder ([StockID] ASC)
CREATE NONCLUSTERED INDEX [IX_PickingContainer] ON #OnSalesOrder ([ContainerID] ASC)

INSERT INTO #OnSalesOrder
SELECT DocID, StockID,  ContainerID, sum(isnull([SOQty],0) - isnull([DNQty],0))
FROM
(
SELECT DD.DocID,DD.StockID, DD.ContainerID,Sum(DD.Qty) as [SOQty], 0  as [DNQty]
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
ON DD.StockID = STK.StockID
WHERE DM.DocType = 'Sales Order'
AND DM.DocStatus in ('Accepted', 'Completed')
AND isnull(DD.ComponentOfLineID ,0) = 0
AND isnull(STK.IsTangible,0) = 1
AND isnull(DM.Archived,0) = 0
GROUP BY DD.DocID , isnull(DM.DueDate,DM.DateCreated),DD.StockID, DD.ContainerID

UNION ALL

SELECT CASE WHEN DMii.DocType = 'Sales Order' THEN DMii.DocID ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN DMi.DocID END END as [SODocID],
DD.StockID, DD.ContainerID, 0 as [SOQty],Sum(DD.Qty)
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType, Archived FROM DEBTOR_MASTER) DMi
ON DM.PreviousDocID = DMi.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType,Archived FROM DEBTOR_MASTER) DMii
ON DMi.PreviousDocID = DMii.DocID
WHERE DM.DocType = 'Dispatch Note'
AND DM.DocStatus in ('Open', 'Completed')
AND isnull(DD.ComponentOfLineID ,0) = 0
AND isnull(STK.IsTangible,0) = 1
AND (DMi.DocType = 'Sales Order' OR DMii.DocType = 'Sales Order')
AND CASE WHEN DMii.DocType = 'Sales Order' THEN isnull(DMii.Archived,0) ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN isnull(DMi.Archived,0) END END = 0
GROUP BY CASE WHEN DMii.DocType = 'Sales Order' THEN DMii.DocID ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN DMi.DocID END END  , isnull(DM.DueDate,DM.DateCreated),DD.StockID, DD.ContainerID
) A
GROUP BY DocID, StockID,  ContainerID


--STEP 2: Create the report
SELECT
DD.LineID AS [LineID],
DM.DocType [DocType],
DM.DocNo AS [DocNo],
ISNULL(PSM.DocStatus, 'New') AS [Status],
DM.ClientPO AS [ClientOrder],
CASE WHEN ISNULL(DM.Delivery, 0) = 0 THEN 'Collection' ELSE 'Delivery'END AS [CollectDeliver],
E.accountnum AS [ClientAcc],
E.Company AS [Client],
REPLACE(ISNULL(DM.[Address],'') + ', ' + ISNULL(DM.City,'') + ', ' + ISNULL(DM.Region,'') + ', ' + ISNULL(DM.Country,'') + ', ' + ISNULL(DM.Code,''), ', , ', '') AS [DeliveryAddress],
CONVERT(VARCHAR, DM.ETA, 120) AS [Delivery Date],U.[Sales Rep] ,ISNULL(UCont.FirstName, '') + ' ' + ISNULL(UCont.Surname,'') AS [TransportController],
CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 111) AS [DueDate],
STK.StockCode AS [Code],
STK.StockDescription AS [Description],
DD.Comments AS [Comments],
LL.value AS [Container],
SB.BatchNumber AS [Batch],
dbo.fnFormatNumber(DD.Qty) AS [QtyToPick],
dbo.fnFormatNumber((ISNULL([Qty In Container], 0)) - (sum(ISNULL(SO.[SalesOrderQtyOutstanding], 0)))) AS [Available],
dbo.fnFormatNumber(isnull(SC.[Qty In Container],0)) AS [QtyInContainer]
FROM DEBTOR_DETAIL DD
LEFT JOIN (SELECT DocID,DocStatus,DocType,DateCompleted,DocNo,EntityID,SalesRepID,DueDate,DivisionID,Delivery,ClientPO,[Address],City,Region,Country,Code,ETA,ControllerID FROM DEBTOR_MASTER) DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID,StockCode,StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum,EntityID,Company FROM Entity) E
ON DM.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN Staff UCont
ON UCont.StaffID = DM.ControllerID
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup WHERE Class LIKE 'StockType') ST
ON STK.StockType = ST.LookupID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupID
LEFT JOIN ( SELECT StockID,ContainerID,SUM(Qty * Ratio) AS [Qty In Container]
FROM AccStockControl
GROUP BY StockID,ContainerID) SC
ON STK.StockID = SC.StockID
AND DD.ContainerID = SC.ContainerID
LEFT JOIN (SELECT * FROM #OnSalesOrder) SO
ON DD.StockID = SO.StockID
AND DD.ContainerID = SO.ContainerID
AND SO.SalesOrderDocID < DD.DocID
LEFT JOIN (SELECT * FROM #OnSalesOrder) DN
ON DD.StockID = DN.StockID
AND DD.ContainerID = DN.ContainerID
AND DN.SalesOrderDocID = DD.DocID
LEFT JOIN (SELECT StockBatchID,BatchNumber FROM AccStockBatch) SB
ON ISNULL(DD.StockBatchID, 0) = SB.StockBatchID
LEFT JOIN (SELECT DISTINCT DocID ,OriginDocType ,OriginDocID,OriginLineID ,Cancelled FROM PICKING_SLIP_DETAIL) PSD
ON DM.DocType = PSD.OriginDocType
AND DD.DocID = PSD.OriginDocID
AND DD.LineID = PSD.OriginLineID
LEFT JOIN (SELECT DISTINCT DocID   ,DocStatus FROM PICKING_SLIP_MASTER) PSM
ON PSD.DocID = PSM.DocID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LD
ON ISNULL(DD.DivisionID, DM.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [Sales Rep] FROM Users) U
ON DM.SalesRepID = U.UserID
WHERE DM.DocType = 'Sales Order'
AND ISNULL(DD.ComponentOfLineID, 0) = 0
AND ISNULL(STK.IsTangible, 0) = 1
AND ISNULL(STK.IsHidden, 0) = 0
AND DM.DocStatus NOT IN ('Rejected', 'Open')
AND ((CharIndex(',' + convert(varchar, STK.StockType) + ',' ,  ',' + @UserStockTypes + ',') > 0) OR @UserStockTypes = '')
AND PSM.Docstatus = 'Back Order'
AND ((E.Company like '%' + @CompanyName + '%' OR E.AccountNum like '%' + @CompanyName + '%') OR @CompanyName IS NULL)
AND ((DD.StockDescription like '%' + @StockDescription + '%' ) OR @StockDescription IS NULL)
AND ((DD.StockCode like '%' + @StockCode + '%') OR @StockCode IS NULL)
AND ((DD.StockCode like '%' + @Search + '%') OR (DD.StockDescription like '%' + @Search + '%') OR (E.Company like '%' + @Search + '%') OR @Search IS NULL)

GROUP BY
DD.LineID,
DM.DocType,
DM.DocNo,
PSM.DocStatus,
DM.ClientPO,
DM.Delivery,
E.AccountNum,
E.Company,
U.[Sales Rep],
DM.DueDate,
DM.DateCompleted,
STK.StockCode,
STK.StockDescription,
LL.value,
SB.BatchNumber,
DD.Qty,
STK.IsTangible,
SC.[Qty In Container],
[DM].[Address],
DM.City,
DM.Region,
DM.Code,
DM.Country,
DM.ETA,
UCont.FirstName,
UCont.Surname,
DD.Comments
HAVING SUM(ISNULL(DN.[SalesOrderQtyOutstanding], 0)) > 0
ORDER BY  CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 111), DM.DocNo
GO