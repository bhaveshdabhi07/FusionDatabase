SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_StockPicking]
(
@UserID int,
@DisplaySummary bit = 1,
@FilterDocID bigint = 0,
@FilterClientID int =0 ,
@FilterClientAccountNumber varchar(4000) ='',
@FilterClientName varchar (4000) ='',
@FilterDocumentNumber bigint =0,
@FilterContainerID int = 0,
@FilterContainer varchar(1000) = '',
@FilterPickerUserID int = 0,
@FilterCheckerUserID int = 0,
@FilterAvailableOnly bit = 1,
@Zone varchar(1000) = '',
@DateFrom datetime = NULL,
@DateTo datetime = NULL
)

AS

--Created by : Hal Fynn
--Created date : 2018/10/11 14:48
--Last modified by : Freddy Schlechter
--Last modified : 2024/12/04 13:07
--Comments : Added DateCompleted

--DECLARE @UserID int = 1
--DECLARE @DisplaySummary bit = 1
--DECLARE @FilterDocID bigint = 0
--DECLARE @FilterClientID int =0  
--DECLARE @FilterClientAccountNumber varchar(4000) =''
--DECLARE @FilterClientName varchar (4000) =''
--DECLARE @FilterDocumentNumber bigint =0
--DECLARE @FilterContainerID int = 0
--DECLARE @FilterContainer varchar(1000) = ''
--DECLARE @FilterPickerUserID int = 0
--DECLARE @FilterCheckerUserID int = 0
--DECLARE @FilterAvailableOnly bit = 1
--DECLARE @Zone varchar(1000) = ''
--DECLARE @DateFrom datetime = NULL
--DECLARE @DateTo datetime = NULL


--cv_Acc_PickingSlip_Man
SET ANSI_WARNINGS OFF
SET NOCOUNT ON

-- STEP 1 : Populate a temporary table with all Sales Order and Dispatch quantities to calculate which orders have stock available
IF OBJECT_ID('tempdb..#OnSalesOrder') IS NOT NULL DROP TABLE #OnSalesOrder
CREATE Table #OnSalesOrder
(
[SalesOrderDocID] Bigint,
[SalesOrderLineID] Bigint,
[DivisionID] int,
[StockID] bigint,
[BatchID] bigint,
[ContainerID] int,
[SalesOrderQtyOutstanding] float,
[DocType] varchar(500),
[EntityID] int,
[DocNo] bigint,
[ClientOrder] varchar(500),
[OrderDescription] varchar(4000),
[Notes] varchar(8000),
[CollectDeliver] varchar(50),
[DeliveryAddress] varchar(8000),
[DeliveryDate] varchar(20),
[DateCompleted] varchar(20),
[Zone] varchar(1000),
[SalesRepID] int,
[DateCreated] varchar(20),
[DueDate] varchar(20),
[TotalExVAT] money,
[TotalInclVAT] money
)

CREATE NONCLUSTERED INDEX [IX_PickingDoc] ON #OnSalesOrder ([SalesOrderDocID] ASC)
CREATE NONCLUSTERED INDEX [IX_PickingStock] ON #OnSalesOrder ([StockID] ASC)
CREATE NONCLUSTERED INDEX [IX_PickingContainer] ON #OnSalesOrder ([ContainerID] ASC)

INSERT INTO #OnSalesOrder
SELECT DocID, max(LineID),DivisionID, StockID,max(BatchID),  ContainerID, sum(isnull([SOQty],0) - isnull([DNQty],0))  as [SalesOrderQtyOutstanding],
max([DocType]), EntityID,max([DocNo]), max([ClientOrder]),MAx([OrderDescription]),max([Notes]),max([CollectDeliver]),
max([DeliveryAddress]),max([Delivery Date]),max([DateCompleted]),max([Zone]),max([SalesRepID]),max([DateCreated]),max([DueDate]),max([TotalExVAT]), max([TotalInclVAT])
FROM
(
SELECT DD.DocID,
max(DD.LineID) as [LineID],
DM.DivisionID,
DD.StockID,
null as [BatchID],
DD.ContainerID,
Sum(DD.Qty) as [SOQty],
0  as [DNQty],
DM.DocType,
DM.DocNo,
DM.EntityID,
DM.ClientPO AS [ClientOrder],
DM.Descr as [OrderDescription],
DM.Memo as [Notes],
CASE WHEN ISNULL(DM.Delivery, 0) = 0 THEN 'Collection' ELSE 'Delivery'END AS [CollectDeliver],
REPLACE(ISNULL(DM.[Address],'') + ', ' + ISNULL(DM.City,'') + ', ' + ISNULL(DM.Region,'') + ', ' + ISNULL(DM.Country,'') + ', ' + ISNULL(DM.Code,''), ', , ', '') AS [DeliveryAddress],
ISNULL(EZ.ZoneName,'') as [Zone],
CONVERT(VARCHAR, DM.ETA, 120) AS [Delivery Date],
CONVERT(VARCHAR, DM.DateCompleted,120) as [DateCompleted],
DM.SalesRepID,
CONVERT(VARCHAR, ISNULL(DM.DateCreated, getdate()),111) AS [DateCreated],
CONVERT(VARCHAR, ISNULL(DM.DueDate, DM.DateCompleted), 111) AS [DueDate],
Sum(DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100) * (1+ isnull(DD.HandlingFeePerc,0) /100 )) as [TotalExVAT],
Sum(DD.PriceEx * DD.Qty * ((100 - isnull(DD.Discperc,0))/100)  * (1+ isnull(DD.HandlingFeePerc,0) /100 ) * (isnull(DD.Tax,0) /100 + 1) ) as [TotalInclVAT]
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
ON DD.StockID = STK.StockID
Left Join EntityAddressZone EZ
ON DM.ZoneID = EZ.EntityAddressZoneID
WHERE DM.DocType = 'Sales Order'
AND DM.DocStatus in ('Accepted', 'Completed')
AND isnull(DD.ComponentOfLineID ,0) = 0
AND isnull(STK.IsTangible,0) = 1
AND isnull(DM.Archived,0) = 0
AND ((@DateFrom IS NULL OR @DateTo IS NULL) OR DM.DateCompleted BETWEEN @DateFrom AND @DateTo)
GROUP BY DD.DocID , isnull(DM.DueDate,DM.DateCreated),DD.StockID, DD.ContainerID,DM.DocNo, DM.DocType, DM.ClientPO,DM.Descr, DM.Memo, ISNULL(DM.Delivery, 0),
DM.Address, EZ.ZoneName, DM.City, DM.Region, DM.Country, DM.Code,ISNULL(DM.DueDate, DM.DateCompleted), DM.ETA, DM.SalesRepID, DM.DateCreated, DM.EntityID,DM.DivisionID, DM.DateCompleted

UNION ALL

SELECT CASE WHEN DMii.DocType = 'Sales Order' THEN DMii.DocID ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN DMi.DocID END END as [SODocID],
null as [LineID],
DM.DivisionID,
DD.StockID,
MAX(DD.StockBatchID),
DD.ContainerID,
0 as [SOQty],
Sum(DD.Qty),
null as [DocType],
null as [DocNo],
DM.EntityID,
null as [ClientOrder],
null as [OrderDescription],
null as [Notes],
null AS [CollectDeliver],
null AS [DeliveryAddress],
null as [Zone],
null AS [Delivery Date],
null as [DateCompleted],
null as [SalesRepID],
null AS [DateCreated],
null AS [DueDate],
null as [TotalExVAT],
null as [TotalInclVAT]
FROM DEBTOR_DETAIL DD
LEFT JOIN DEBTOR_MASTER DM
ON DD.DocID = DM.DocID
LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType, Archived FROM DEBTOR_MASTER) DMi
ON DM.PreviousDocID = DMi.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocType, Archived FROM DEBTOR_MASTER) DMii
ON DMi.PreviousDocID = DMii.DocID
WHERE DM.DocType = 'Dispatch Note'
AND DM.DocStatus in ('Open', 'Completed')
AND isnull(DD.ComponentOfLineID ,0) = 0
AND isnull(STK.IsTangible,0) = 1
AND (DMi.DocType = 'Sales Order' OR DMii.DocType = 'Sales Order')
AND CASE WHEN DMii.DocType = 'Sales Order' THEN isnull(DMii.Archived,0) ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN isnull(DMi.Archived,0) END END = 0
AND ((@DateFrom IS NULL OR @DateTo IS NULL) OR DM.DateCompleted BETWEEN @DateFrom AND @DateTo)
GROUP BY CASE WHEN DMii.DocType = 'Sales Order' THEN DMii.DocID ELSE CASE WHEN DMi.DocType = 'Sales Order' THEN DMi.DocID END END  , isnull(DM.DueDate,DM.DateCreated),DD.StockID, DD.ContainerID, DM.EntityID,DM.DivisionID
) A
GROUP BY DocID, StockID,  ContainerID,EntityID,DivisionID


/*************************************************************************************
SUMMARY REPORT
**************************************************************************************/

IF @DisplaySummary = 1
BEGIN
--STEP 2-A: Create the Summary report
SELECT
CONVERT(BIGINT,DD.[SalesOrderDocID]) AS [DocID],
CONVERT(VARCHAR,DD.DocType) as [DocType],
CONVERT(INT,DD.DocNo) AS [DocNo],
MAX(CONVERT(VARCHAR,ISNULL(PSM.DocStatus, 'New'))) AS [Status],
CONVERT(VARCHAR,DD.[ClientOrder]) AS [ClientOrder],
CONVERT(VARCHAR,DD.[OrderDescription]) AS [OrderDescription],
CONVERT(VARCHAR,DD.[Notes]) AS [Notes],
CONVERT(VARCHAR,DD.[CollectDeliver]) AS [CollectDeliver],
CONVERT(VARCHAR,E.accountnum) AS [ClientAcc],
CONVERT(VARCHAR,E.Company) AS [Client],
CONVERT(VARCHAR,DD.[DeliveryAddress]) AS [DeliveryAddress],
CONVERT(VARCHAR,DD.[Zone]) as [Zone],
CONVERT(VARCHAR,DD.[DeliveryDate]) AS [DeliveryDate],
CONVERT(VARCHAR,U.[SalesRep]) AS [SalesRep],
stf.[StaffPicture] as [SalesRepPic],
CONVERT(VARCHAR,DD.[DateCreated]) AS [DateCreated],
CONVERT(VARCHAR,DD.[DueDate]) AS [DueDate],
sum(DD.SalesOrderQtyOutstanding) AS [QtyToPick],
sum(ISNULL(SC.[Qty In Container], 0)) AS [Available],
sum(isnull(SC.[Qty In Container],0)) AS [QtyInContainer],
CONVERT(DECIMAL,sum(DD.[TotalExVAT])) as [TotalExVAT],
CONVERT(DECIMAL,sum(DD.[TotalInclVAT])) as [TotalInclVAT],
ISNULL(STK.RequiresBatchNo,0) as RequiresBatchNo,
ISNULL(STK.RequiresScanning,0) as RequiresScanning,
CONVERT(VARCHAR,DD.[DateCompleted]) as [DocumentDate]
FROM #OnSalesOrder DD
LEFT JOIN (SELECT StockID,StockCode,StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden,ISNULL(RequiresScanning,0) as [RequiresScanning],ISNULL(RequiresBatchNo,0) as [RequiresBatchNo]  FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum,EntityID,Company FROM Entity) E
ON DD.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
ON DD.ContainerID = LL.LinkLookupID
LEFT JOIN (SELECT * FROM Lookup) LU
ON STK.SoldBy = LU.LookupID
LEFT JOIN (SELECT * FROM Lookup WHERE Class LIKE 'StockType') ST
ON STK.StockType = ST.LookupID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockSubType') SST
ON STK.SubTypeID = SST.LinkLookupID
LEFT JOIN ( SELECT  StockID,ContainerID,SUM(Qty * Ratio) AS [Qty In Container]
FROM AccStockControl
GROUP BY StockID,ContainerID) SC
ON STK.StockID = SC.StockID
AND DD.ContainerID = SC.ContainerID
LEFT JOIN (SELECT distinct  DocID ,OriginDocType ,OriginDocID,OriginLineID ,Cancelled, PickedBy, CheckedBy  FROM PICKING_SLIP_DETAIL) PSD
ON DD.DocType = PSD.OriginDocType collate Database_Default
AND DD.SalesOrderDocID = PSD.OriginDocID
AND DD.SalesOrderLineID    = PSD.OriginLineID
LEFT JOIN (SELECT DISTINCT DocID   ,DocStatus FROM PICKING_SLIP_MASTER) PSM
ON PSD.DocID = PSM.DocID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LD
ON ISNULL(DD.DivisionID, DD.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [SalesRep],StaffID FROM Users) U
ON DD.SalesRepID = U.UserID
LEFT JOIN Staff stf
ON U.StaffID = stf.StaffID
WHERE DD.DocType = 'Sales Order'
AND ISNULL(STK.IsTangible, 0) = 1
AND ISNULL(STK.IsHidden, 0) = 0
--{where}
/********FILTERING****************/
AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID)
AND (isnull(@FilterDocID,0) = 0 OR DD.SalesOrderDocID = @FilterDocID)
AND (isnull(@FilterClientID,0) = 0 OR DD.EntityID = @FilterClientID)
AND (isnull(@FilterClientAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterClientAccountNumber + '%')
AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%' OR DD.ClientOrder LIKE '%' + @FilterClientName +'%' OR DD.SalesOrderDocID LIKE '%' + @FilterClientName + '%')
AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DD.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%'  OR DD.ClientOrder LIKE '%' + Convert(varchar,@FilterDocumentNumber) +'%')
AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterClientName + '%')
AND (isnull(@FilterPickerUserID,0) = 0 OR PSD.PickedBy  = @FilterPickerUserID OR  PSD.PickedBy is null)
AND (isnull(@FilterCheckerUserID,0) = 0 OR PSD.CheckedBy = @FilterCheckerUserID OR PSD.CheckedBy is null)
AND (ISNULL(@Zone,'') = '' OR DD.[Zone] LIKE @Zone)
/********FILTERING****************/
GROUP BY
DD.SalesOrderDocID ,
DD.DocType,
DD.DocNo,
--PSM.DocStatus,
DD.ClientOrder,
DD.OrderDescription,
DD.Notes ,
DD.CollectDeliver,
E.AccountNum,
E.Company,
U.[SalesRep],
stf.StaffPicture,
DD.DueDate,
DD.DateCreated,
DD.[DeliveryAddress],
DD.[Zone],
DD.DeliveryDate,
STK.RequiresBatchNo,
STK.RequiresScanning,
DD.[DateCompleted]
HAVING SUM(ISNULL(DD.[SalesOrderQtyOutstanding], 0)) > 0
--{having}
ORDER BY  DD.DueDate , DD.DocNo
END


/*************************************************************************************
DETAILED REPORT
**************************************************************************************/

IF @DisplaySummary = 0
BEGIN
--STEP 2-B: Create the detailed report
SELECT
CONVERT(BIGINT,DD.SalesOrderLineID)  AS [LineID],
CONVERT(BIGINT,DD.SalesOrderDocID)  as [DocID],
CONVERT(VARCHAR,DD.[DocType]) as [DocType],
CONVERT(int,DD.DocNo) as [DocNo],
CONVERT(VARCHAR,ISNULL(PSM.DocStatus, 'New')) AS [Status],
CONVERT(VARCHAR,DD.[ClientOrder]) as [ClientOrder],
CONVERT(VARCHAR,DD.[CollectDeliver]) as [CollectDeiver],
CONVERT(VARCHAR,E.accountnum) AS [ClientAcc],
CONVERT(VARCHAR,E.Company) AS [Client],
CONVERT(VARCHAR,DD.[DeliveryAddress]) as [DeliveryAddress],
CONVERT(VARCHAR,DD.[Zone]) as [Zone],
CONVERT(VARCHAR,DD.[DeliveryDate],103) as [DeliveryDate],
CONVERT(VARCHAR,U.[SalesRep]) as [SalesRep],
stf.[StaffPicture] as [SalesRepPic],
CONVERT(VARCHAR,'') AS [TransportController],
CONVERT(VARCHAR,DD.[DueDate],103) as [DueDate],
CONVERT(bigint,DD.StockID) as [StockID],
CONVERT(VARCHAR,STK.StockCode) AS [Code],
CONVERT(VARCHAR,STK.StockDescription) AS [Description],
CONVERT(VARCHAR,'') AS [Comments],
CONVERT(int,DD.ContainerID) as [ContainerID],
CONVERT(VARCHAR,LL.value) AS [Container],
CONVERT(VARCHAR,STK.DefaultBinName) as [BinName],
CONVERT(VARCHAR,SB.BatchNumber) AS [Batch],
DD.[SalesOrderQtyOutstanding] AS [QtyToPick],
ISNULL([Qty In Container], 0) - sum(ISNULL(SO.[SalesOrderQtyOutstanding], 0)) AS [Available],
isnull(SC.[Qty In Container],0) AS [QtyInContainer],
ISNULL(STK.RequiresBatchNo,0) as RequiresBatchNo,
ISNULL(STK.RequiresScanning,0) as RequiresScanning,
CONVERT(VARCHAR,DD.[DateCompleted]) as [DocumentDate]
FROM #OnSalesOrder DD
LEFT JOIN (SELECT StockID, CASE WHEN isnull(Barcode,'') ='' THEN StockCode ELSE Barcode END as [StockCode],StockDescription,SoldBy,StockType,SubTypeID,IsTangible,IsHidden, DefaultBinName,ISNULL(RequiresScanning,0) as [RequiresScanning],ISNULL(RequiresBatchNo,0) as RequiresBatchNo  FROM AccStock) STK
ON DD.StockID = STK.StockID
LEFT JOIN (SELECT accountnum,EntityID,Company FROM Entity) E
ON DD.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM LinkLookup WHERE class LIKE 'StockContainer') LL
ON DD.ContainerID = LL.LinkLookupID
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
AND SO.SalesOrderDocID < DD.SalesorderDocID
LEFT JOIN (SELECT DISTINCT DocID ,OriginDocType ,OriginDocID,OriginLineID ,Cancelled, PickedBy, CheckedBy  FROM PICKING_SLIP_DETAIL) PSD
ON DD.DocType = PSD.OriginDocType collate Database_Default
AND DD.SalesOrderDocID = PSD.OriginDocID
AND DD.SalesOrderLineID    = PSD.OriginLineID
LEFT JOIN (SELECT DISTINCT DocID   ,DocStatus FROM PICKING_SLIP_MASTER) PSM
ON PSD.DocID = PSM.DocID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LD
ON ISNULL(DD.DivisionID, DD.DivisionID) = LD.LookupID
LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(SurName, '') AS [SalesRep],StaffID FROM Users) U
ON DD.SalesRepID = U.UserID
LEFT JOIN Staff stf
ON U.StaffID = stf.StaffID
LEFT JOIN (SELECT * FROM AccStockBatch ) SB
ON DD.BatchID = SB.StockBatchID
WHERE DD.DocType = 'Sales Order'
AND ISNULL(STK.IsTangible, 0) = 1
AND ISNULL(STK.IsHidden, 0) = 0
--{where}
/********FILTERING****************/
AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID)
AND (isnull(@FilterDocID,0) = 0 OR DD.SalesOrderDocID = @FilterDocID)
AND (isnull(@FilterClientID,0) = 0 OR DD.EntityID = @FilterClientID)
AND (isnull(@FilterClientAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterClientAccountNumber + '%')
AND (isnull(@FilterClientName,'') = '' OR E.Company  like '%' + @FilterClientName + '%'  OR DD.ClientOrder LIKE '%' + @FilterClientName +'%' OR DD.SalesOrderDocID LIKE '%' + @FilterClientName + '%')
AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DD.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%'  OR DD.ClientOrder LIKE '%' + Convert(varchar,@FilterDocumentNumber) +'%')
AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterContainer  + '%')
AND (isnull(@FilterPickerUserID,0) = 0 OR PSD.PickedBy  = @FilterPickerUserID OR  PSD.PickedBy is null)
AND (isnull(@FilterCheckerUserID,0) = 0 OR PSD.CheckedBy = @FilterCheckerUserID OR PSD.CheckedBy is null)
AND (ISNULL(@Zone,'') = '' OR DD.[Zone] LIKE @Zone)
/********FILTERING****************/
GROUP BY
DD.SalesOrderLineID ,
DD.StockID,
STK.StockCode,
STK.StockDescription,
DD.SalesOrderDocID ,
DD.DocType,
DD.DocNo,
PSM.DocStatus,
DD.ClientOrder,
DD.OrderDescription,
DD.Notes ,
DD.CollectDeliver,
E.AccountNum,
E.Company,
U.[SalesRep],
stf.StaffPicture,
DD.DueDate,
DD.DateCreated,
DD.[DeliveryAddress],
DD.[Zone],
DD.DeliveryDate ,
dd.TotalExVAT,
DD.TotalInclVAT ,
DD.ContainerID,
LL.Value,
SC.[Qty In Container] ,
SB.BatchNumber,
STK.DefaultBinName ,
DD.[SalesOrderQtyOutstanding],
STK.RequiresBatchNo,
STK.RequiresScanning,
DD.[DateCompleted]
HAVING SUM(ISNULL(DD.[SalesOrderQtyOutstanding], 0)) > 0
ORDER BY DD.DueDate , DD.DocNo, STK.StockCode

END
SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO