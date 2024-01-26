SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Stock_Availability_Collection]
(
@Date datetime,
@HideContainers bit,
@HideSerialNumbers bit,
@HideBatchNumbers bit,
@HideDimensions bit,
@DocID bigint,
@DocType varchar(500),
@StockID varchar(MAX)=null
)

AS

--Created by    : Hal Fynn
--Created date  : 2017/10/07 19:15
--Modified by : Freddy
--Last modified : 2022/08/03 15:13

/*
DECLARE @Date as datetime
DECLARE @HideContainers as bit
DECLARE @HideSerialNumbers as bit
DECLARE @HideBatchNumbers as bit
DECLARE @HideDimensions as bit
DECLARE @DocID as bigint
DECLARE @DocType as varchar(500)
SET @Date = getdate()
SET @HideContainers =1
SET @HideSerialNumbers =1
SET @HideBatchNumbers = 1
SET @HideDimensions = 1
SET @DocID =0
SET @DocType = ''
*/

SET NOCOUNT ON
SET ANSI_WARNINGS OFF

IF OBJECT_ID('tempdb..#StockCount') IS NOT NULL DROP TABLE #StockCount



CREATE Table #StockCount
(
DocID Bigint,
DocType Varchar(100),
StockID Bigint,
ContainerID int,
ProjectID int,
StockBatchID bigint,
SerialNumber varchar(255),
QtyOnSalesOrder float,
QtyOnDispatchNote float,
QtyOnPurchaseOrder float,
QtyOnGRN float,
QtyBeingManufactured float,
QtyNeededForManufacture float,
QtyInContainer float,
QtyRequiredOnThisDoc float,
LineID Bigint,
PriceCategoryID bigint,
SplitQty float,
SplitLength float,
SplitWidth float,
SplitHeight float
)



--Get Sales Order quantities
INSERT INTO #StockCount (Docid, DocType, StockID,ContainerID,QtyOnSalesOrder,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight )
SELECT DM.DocID, DM.DocType, StockID, DD.ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL DD
ON DM.DocID = DD.DocID
WHERE DM.DocType = 'Sales Order'
AND DM.DocStatus in ( 'Accepted', 'Completed')
AND DM.DateCompleted <= @Date
AND isnull(DM.Archived,0) = 0
AND ISNULL(DD.ComponentOfLineID,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))

--Get Dispatch Note quantities (Only want linked dispatch notes, not ad-hoc ones, since this is used to determine oustanding sales order quantities)
INSERT INTO #StockCount (DocID, DocType,StockID,ContainerID,QtyOnDispatchNote,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT DM.DocID, DM.DocType, StockID, DD.ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight  
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL DD ON DM.DocID = DD.DocID
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM DEBTOR_MASTER ) DMP1
ON ISNULL(DM.PreviousDocID,0) = ISNULL(DMP1.DocID,-1)
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM DEBTOR_MASTER ) DMP2
ON ISNULL(DMP1.PreviousDocID,0) = ISNULL(DMP2.DocID,-1)
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM DEBTOR_MASTER ) DMP3
ON ISNULL(DMP2.PreviousDocID,0) = ISNULL(DMP3.DocID,-1)
WHERE DM.DocType = 'Dispatch Note'
AND DM.DocStatus in ('Accepted', 'Completed')
AND DM.DateCompleted <= @Date
AND DM.PreviousDocID is not null
AND isnull(CASE
WHEN DMP3.DocType ='Sales Order' THEN DMP3.DocID
WHEN DMP2.DocType = 'Sales Order' THEN DMP2.DocID
WHEN DMP1.DocType = 'Sales Order' THEN DMP1.DocID
END,-1) IN (SELECT DocID FROM #StockCount WHERE DocType = 'Sales Order')
AND isnull(DM.Archived,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))


--Get Job quantities (Only want linked jobs, not ad-hoc ones, since this is used to determine oustanding sales order quantities)
INSERT INTO #StockCount (DocID, DocType, StockID,ContainerID,QtyOnDispatchNote,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT DM.DocID, DM.DocType, DM.StockID, DM.ContainerID, - DM.Qty * DM.Ratio , isnull(DD.ProjectID,DM.ProjectID), DM.StockBatchID, DM.SplitQty ,SplitLength, SplitWidth, SplitHeight  
FROM AccStockControl  DM
LEFT JOIN Job_Stock DD
ON isnull(DM.DocID,0) = isnull(DD.DocID,0)  AND isnull(DM.LineID,0) = isnull(DD.LineID,0)
LEFT JOIN (SELECT ProjectID, FromDocID, Archived FROM Projects  WHERE FromDoc = 'Sales Order') P
ON isnull(DD.DocID,0) = isnull(P.ProjectID,0)
LEFT JOIN (SELECT distinct DocID FROM #StockCount WHERE DocType = 'Sales Order') S
ON  isnull(P.FromDocID,0) = isnull(S.DocID,0)
WHERE DM.DocType = 'Job'
AND DM.AdjustDate  <= @Date
AND P.FromDocID is not null
AND S.DocID is not null
AND isnull(P.Archived,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
-------------------------------------------------------------------------
--Get Contract quantities
INSERT INTO #StockCount (Docid, DocType, StockID,ContainerID,QtyOnSalesOrder,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight )
SELECT DM.ProjectID, 'Contract', DD.StockID, DD.ContainerID, DD.Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight
FROM Projects DM
LEFT JOIN Contract_Detail DD ON DM.ProjectID = DD.DocID
WHERE DM.IsContract = 1
AND DM.DateCompleted <= @Date
AND isnull(DM.Archived,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
----------------------------------------------------------------------------

--Get Purchase Order quantities
INSERT INTO #StockCount (DocID, DocType, StockID,ContainerID,QtyOnPurchaseOrder,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT DM.DocID, DM.DocType, DD.StockID, ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), null as [StockBatchID], SplitQty,SplitLength, SplitWidth, SplitHeight
FROM CREDITOR_MASTER DM
LEFT JOIN CREDITOR_DETAIL DD
ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock) STK
ON isnull(DD.StockID,0) = isnull(STK.StockID,0)
Left Join UNRECEIVED_DETAIL UD
ON DD.LineID = UD.OriginLineID
AND DM.DocType = UD.OriginDocType
AND DD.DocID = UD.OriginDocID
WHERE DM.DocType = 'Purchase Order'
AND DM.DocStatus in ( 'Accepted', 'Completed')
--AND isnull(DM.DueDate, DM.DateCompleted ) >=  DateAdd(Month,-3,@Date)
AND DM.DateCompleted <= @Date
AND isnull(DM.Archived,0) = 0
AND ISNULL(UD.Cancelled,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))


--Get Goods Received Note quantities (Only want linked Goods Received Notes, not ad-hoc ones, since this is used to determine oustanding purchase order quantities)
INSERT INTO #StockCount (DocID, DocType, StockID,ContainerID,QtyOnGRN,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT DM.DocID, DM.DocType, DD.StockID, ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), null as [StockBatchID], SplitQty,SplitLength, SplitWidth, SplitHeight  
FROM CREDITOR_MASTER DM
LEFT JOIN CREDITOR_DETAIL DD
ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM CREDITOR_MASTER ) DMP1
ON ISNULL(DM.PreviousDocID,0) = ISNULL(DMP1.DocID,-1)
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM CREDITOR_MASTER ) DMP2
ON ISNULL(DMP1.PreviousDocID,0) = ISNULL(DMP2.DocID,-1)
LEFT JOIN (SELECT DocID,DocType, PreviousDocID FROM CREDITOR_MASTER ) DMP3
ON ISNULL(DMP2.PreviousDocID,0) = ISNULL(DMP3.DocID,-1)
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock) STK
ON isnull(DD.StockID,0) = isnull(STK.StockID,0)
WHERE DM.DocType = 'Goods Received Note'
AND DM.DocStatus in ('Accepted', 'Completed')
AND DM.DateCompleted <= @Date
AND DM.PreviousDocID is not null
AND isnull(CASE
WHEN DMP3.DocType ='Purchase Order' THEN DMP3.DocID
WHEN DMP2.DocType = 'Purchase Order' THEN DMP2.DocID
WHEN DMP1.DocType = 'Purchase Order' THEN DMP1.DocID
END,-1) IN (SELECT DocID FROM #StockCount WHERE DocType = 'Purchase Order')
AND isnull(DM.Archived,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))


--Get Regular Manufacturing job quantities (in and out)
INSERT INTO #StockCount (DocID, DocType, StockID,ContainerID, QtyBeingManufactured, QtyNeededForManufacture,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT MM.DocID, 'Manufacturing',MM.StockID,
CASE WHEN isnull(MM.ComponentOfLineID,0) = 0  THEN MM.ToContainerID ELSE MM.FromContainerID END as [ContainerID],
CASE WHEN isnull(MM.ComponentOfLineID,0) = 0  THEN MM.Qty ELSE 0 END As [QtyBeingManufactured],
CASE WHEN isnull(MM.ComponentOfLineID,0) <> 0  THEN MM.Qty ELSE 0 END As [QtyNeededForManufacture],
M.ProjectID, null, SplitQty,SplitLength, SplitWidth, SplitHeight
FROM AccMANUFACTURE M
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON isnull(M.DocID,0) = isnull(MM.DocID,0)
WHERE M.DateCreated  <= @Date
AND isnull(M.DateCompleted,getdate()) >=  DateAdd(Month,-12, getdate())
AND isnull(M.IsSplitManufacturing,0) = 0
AND isnull(M.Archived,0) = 0
AND isnull(MM.RepairsCompleted,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, MM.StockID) +',' ,  ',' + @StockID + ',') > 0))

--Get Split Manufacturing job quantities (in and out)
INSERT INTO #StockCount (DocID, DocType, StockID,ContainerID, QtyBeingManufactured, QtyNeededForManufacture,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT MM.DocID, 'Manufacturing',MM.StockID,
CASE WHEN isnull(MM.ComponentOfLineID,0) = 0  THEN MM.FromContainerID ELSE MM.ToContainerID END as [ContainerID],
CASE WHEN isnull(MM.ComponentOfLineID,0) <> 0  THEN - MM.Qty ELSE 0 END As [QtyBeingManufactured],
CASE WHEN isnull(MM.ComponentOfLineID,0) = 0  THEN - MM.Qty ELSE 0 END As [QtyNeededForManufacture],
M.ProjectID, null, -SplitQty,SplitLength, SplitWidth, SplitHeight
FROM AccMANUFACTURE M
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON isnull(M.DocID,0) = isnull(MM.DocID,0)
WHERE M.DateCreated <= @Date
AND isnull(M.DateCompleted,getdate()) >=  DateAdd(Month,-12, getdate())
AND isnull(M.IsSplitManufacturing,0) = 1
AND isnull(M.Archived,0) = 0
AND isnull(MM.RepairsCompleted,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, MM.StockID) +',' ,  ',' + @StockID + ',') > 0))

--Get actual quantities in containers  (Non-Splittable Items)
INSERT INTO #StockCount (StockID,ContainerID, QtyInContainer ,ProjectID,StockBatchID, SerialNumber)
SELECT SC.StockID,ContainerID,sum(SC.Qty * SC.Ratio),SC.ProjectID, SC.StockBatchID, SC.SerialNumber
FROM AccStockControl SC
LEFT JOIN (SELECT StockID, IsSplittable, SplitType  FROM AccStock) STK
ON isnull(SC.StockID,0) = isnull(STK.StockID ,0)
WHERE SC.AdjustDate  <= @Date
AND isnull(STK.IsSplittable,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, SC.StockID) +',' ,  ',' + @StockID + ',') > 0))
GROUP BY SC.StockID,ContainerID,SC.ProjectID, SC.StockBatchID, SC.SerialNumber


--Get actual quantities in containers  (Splittable Items)
INSERT INTO #StockCount (StockID,ContainerID, QtyInContainer ,ProjectID,StockBatchID, SerialNumber, SplitQty,SplitLength, SplitWidth, SplitHeight)
SELECT SC.StockID,ContainerID,sum(SC.Qty * SC.Ratio) as [TotalQty],SC.ProjectID, SC.StockBatchID, SC.SerialNumber,
sum(CASE WHEN SC.Qty > 0 THEN SC.SplitQty  ELSE 0 END) as [Pieces],
sum(CASE WHEN SC.Qty < 0 THEN -1 ELSE 1 END * [Length]) as [Length],[Width], [Height]
FROM AccStockControl SC
LEFT JOIN (SELECT StockID, IsSplittable, SplitType  FROM AccStock) STK
ON isnull(SC.StockID,0) = isnull(STK.StockID ,0)
WHERE SC.AdjustDate  <= @Date
AND isnull(STK.IsSplittable,0) <> 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, SC.StockID) +',' ,  ',' + @StockID + ',') > 0))
GROUP BY SC.StockID,ContainerID,SC.ProjectID, SC.StockBatchID, SC.SerialNumber,
[Width], [Height]



--Get the quantities on the passing document (if there is one), used to determine indivial document's stock availability.
IF isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Quote', 'Cost Estimate')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc ,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT StockID, ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DD.LineID, DD.PriceCategoryID  
FROM COST_ESTIMATE_MASTER DM
LEFT JOIN COST_ESTIMATE_DETAIL DD ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
WHERE DM.DocID = @DocID AND ISNULL(DD.ComponentOfLineID,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
IF isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT StockID, DD.ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DD.LineID, DD.PriceCategoryID  
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL DD ON isnull(DM.DocID,0) = isnull(DD.DocID,0)
WHERE DM.DocID = @DocID  AND ISNULL(DD.ComponentOfLineID,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
IF  isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Manufacturing')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID, QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT MM.StockID,
MM.FromContainerID as [ContainerID],
    MM.Qty As [QtyNeededForManufacture],
M.ProjectID, null, SplitQty,SplitLength, SplitWidth, SplitHeight, MM.LineID, null as [PriceCategoryID]
FROM AccMANUFACTURE M
LEFT JOIN AccMANUFACTURE_MATERIALS MM
ON isnull(M.DocID,0) = isnull(MM.DocID,0)
WHERE M.DocID = @DocID AND isnull(MM.ComponentOfLineID,0) <> 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, MM.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
IF  isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Project', 'Job')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT StockID, DD.ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DD.LineID, DD.PriceCategoryID
FROM Projects DM
LEFT JOIN Job_Stock DD ON isnull(DM.ProjectID,0) = isnull(DD.DocID,0)
WHERE DM.ProjectID = @DocID  AND ISNULL(DD.ComponentOfLineID,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
--------------------------------------------------------------------------------------------------------------
IF  isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Contract')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT StockID, DD.ContainerID, Qty, isnull(DD.ProjectID,DM.ProjectID), DD.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DD.LineID, DD.PriceCategoryID
FROM Projects DM
LEFT JOIN Contract_Detail DD ON isnull(DM.ProjectID,0) = isnull(DD.DocID,0)
WHERE DM.ProjectID = @DocID  AND ISNULL(DD.ComponentOfLineID,0) = 0
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DD.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
-------------------------------------------------------------------------------------------------------------------
IF  isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Requisition', 'Stock Transfer','Stock Disbursement', 'Expense Claim')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT DM.StockID, DM.FromContainerID, DM.Qty , DM.ProjectID, DM.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DM.DocID, DM.PriceCategoryID
FROM EXPENDITURE_MASTER  DM
WHERE DM.ProjectID = @DocID
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DM.StockID) +',' ,  ',' + @StockID + ',') > 0))
END
-------------------------------------------------------------------------------------------------------------------
IF  isnull(@DocID,0) <> 0 AND isnull(@DocType,'') in ('Stock Transfer')
BEGIN
INSERT INTO #StockCount (StockID,ContainerID,QtyRequiredOnThisDoc,ProjectID,StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, LineID, PriceCategoryID )
SELECT DM.StockID, DM.FromContainerID, DM.Qty , DM.ProjectID, DM.StockBatchID, SplitQty,SplitLength, SplitWidth, SplitHeight, DM.DocID, DM.PriceCategoryID
FROM EXPENDITURE_MASTER  DM
WHERE DM.DocID = @DocID
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, DM.StockID) +',' ,  ',' + @StockID + ',') > 0))
END

--Ensure serial numbers are never blanks
UPDATE #StockCount SET SerialNumber = null WHERE rtrim(isnull(SerialNumber,'')) =''


--Hide containers, serail numbers, and batch numbers as necessary
IF  @HideContainers = 1
BEGIN
UPDATE #StockCount SET ContainerID = null
END
IF  @HideSerialNumbers = 1
BEGIN
UPDATE #StockCount SET SerialNumber = null
END
IF  @HideBatchNumbers = 1
BEGIN
UPDATE #StockCount SET StockBatchID = null
END
IF  @HideDimensions  = 1
BEGIN
UPDATE #StockCount SET SplitQty = null, SplitLength = null, SplitWidth = null, SplitHeight = null
END


--FINAL REPORT
SELECT
S.StockID,
S.ContainerID,
S.StockBatchID,
isnull(LC.Value,'All') as [Container],
LT.Value as [Type],
LST.Value as [SubType],
STK.StockCode as [Code],
STK.StockDescription as [Description],
STK.Barcode,
isnull(S.SerialNumber,'All') as [SerialNumber],
isnull(SB.BatchNumber,'All') as [BatchNumber],
CASE WHEN STK.IsSplittable = 1 THEN Sum(isnull(S.SplitQty,0)) ELSE null END as [Pieces],
CASE WHEN @HideDimensions = 1 THEN
'All'
ELSE
convert(varchar,round(isnull(S.SplitLength,STK.[Length]) ,4)) +'m x ' + convert(varchar,round(isnull(S.SplitWidth,STK.[Width]),4)) + 'm x ' + convert(varchar,round(isnull(S.SplitHeight,STK.[Height]),4))   +'m'
END as [Dimensions],
LUOM.Value as [Unit],
SUM(isnull(S.QtyInContainer,0)) as [QtyInContainer],
SUM(isnull(S.QtyOnSalesOrder,0)) - Sum(isnull(S.QtyOnDispatchNote,0)) as [QtyOnSO],
SUM(isnull(S.QtyneededforManufacture,0))  as [QtyNeededForManufacture],
SUM(isnull(S.QtyInContainer,0)) -  SUM(isnull(S.QtyneededforManufacture,0))  - ( SUM(isnull(S.QtyOnSalesOrder,0)) - Sum(isnull(S.QtyOnDispatchNote,0)))   as [Available],
SUM(isnull(S.QtyOnPurchaseOrder,0)) - Sum(isnull(S.QtyOnGRN,0)) as [QtyOnPO],
SUM(isnull(S.QtyBeingManufactured,0))  as [QtyBeingManufactured],
SUM(isnull(S.QtyRequiredOnThisDoc,0)) as [QtyRequiredOnThisDoc],
isnull(STK.LeadTime,0) as [LeadTime]
FROM #StockCount S
LEFT JOIN (SELECT StockID,StockCode,StockDescription,StockType,SubTypeID,JournalID, DefaultbinName,
PurchasedBy, SoldBy, IsTangible, IsSplittable, SplitType, Barcode, LeadTime,
[Length]/1000 as [Length], [Width]/1000 as [Width], [Height] /1000 as [Height]
FROM AccStock) STK
ON isnull(S.StockID,0) = isnull(STK.StockID,0)
LEFT JOIN LinkLookup LC
ON isnull(S.ContainerID,0) = isnull(LC.LinkLookupID,0)
LEFT JOIN Lookup LT
ON isnull(STK.StockType,0) = isnull(LT.LookupID,0)
LEFT JOIN LinkLookup LST
ON isnull(STK.SubTypeID,0)  = isnull(LST.LinkLookupID,0)
LEFT JOIN (SELECT * FROM AccStockBatch) SB
ON isnull(S.StockBatchID,0) = isnull(SB.StockBatchID,0)
LEFT JOIN Lookup LUOM
ON isnull(STK.SoldBy,0) = isnull(LUOM.LookupID,0)
WHERE STK.IsTangible = 1
AND (ISNULL(@StockID,'') = '' OR (CharIndex(',' + convert(varchar, S.StockID) +',' ,  ',' + @StockID + ',') > 0))

GROUP BY S.StockID,S.StockBatchID, LC.Value, LT.Value, LST.Value,STK.StockCode, STK.StockDescription, STK.Barcode,LUOM.Value,STK.LeadTime,S.ContainerID,
isnull(S.SerialNumber,'All'), isnull(SB.BatchNumber,'All'),
STK.IsSplittable,
CASE WHEN @HideDimensions = 1 THEN 'All' ELSE convert(varchar,round(isnull(S.SplitLength,STK.[Length]) ,4)) +'m x ' + convert(varchar,round(isnull(S.SplitWidth,STK.[Width]),4)) + 'm x ' + convert(varchar,round(isnull(S.SplitHeight,STK.[Height]),4))   +'m' END

HAVING  ( CASE WHEN isnull(@DocType,'') = '' THEN 1 ELSE SUM(isnull(S.QtyRequiredOnThisDoc,0))  END > 0)

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO