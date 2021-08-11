SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_RPT_StockReOrder]
(
@UserID bigint,
@DateFrom datetime,
@DateTo datetime,
@FilterDivsionIDs varchar(8000) = '',
@FilterReportHeading varchar(8000) = '',
@FilterStockCode varchar(8000) ='',
@FilterStockDescription varchar(8000) ='',
@FilterStockType varchar(8000) ='',
@FilterStockSubType varchar(8000) ='',
@FilterContainerIDs varchar(8000)  = '',
@FilterBinIDs varchar(8000)  = '',
@GLFrom bigint = 0,
@GLTo bigint = 0
)
AS

--Created by : Hal Fynn
--Created date : 2019/10/11 14:49
--Last modified by : Hal Fynn
--Last modified : 2019/10/25 13:39

SET NOCOUNT ON
SET ANSI_WARNINGS OFF


DECLARE @StartDate as datetime
DECLARE @NoOfMonthsBack as float = 6
SET @StartDate = DateAdd(Month,- @NoOfMonthsBack, @DateFrom)
DECLARE @NoOfMonthsForward as float = ceiling(datediff(day, @DateFrom, @DateTo) / 30.4375)




IF OBJECT_ID('tempdb..#ReorderRpt') IS NOT NULL
DROP TABLE #ReorderRpt

CREATE TABLE #ReorderRpt
(
StockID Bigint,
StockCode varchar(4000),
StockDescription varchar(8000),
StockType varchar(1000),
StockSubType varchar(1000),
SupplierID int,
SupplierAccount varchar(4000),
Supplier varchar(4000),
DivisionID int,
Division varchar(1000),
DateCreated date,
QtyOnHand float,
QtyOutInPeriod float,
PastPeriodInMonths float,
AvgOutPerMonth float,
NoOfTransactions bigint,
MonthsToStockOutage float,
MovementSpeed varchar(100),
MovementRank int,
QtyOnPO float,
QtyOnSO float,
QtyOnWIP float,
QtyToOrder float,
AvgDaysOnPO float,
MinStockLevel float
)


INSERT INTO #ReorderRpt (StockID,StockCode, StockDescription, StockType, StockSubType, SupplierID, SupplierAccount, Supplier, DivisionID, Division, DateCreated,QtyOnHand,QtyOutInPeriod,PastPeriodInMonths,AvgOutPerMonth,NoOfTransactions,MonthsToStockOutage,QtyOnWIP,QtyToOrder,MinStockLevel)
SELECT
STK.StockID,
STK.StockCode,
CASE WHEN isnull(STK.Discontinued, 0) = 1 THEN '(Discontinued) ' ELSE '' END + STK.StockDescription ,
isnull(LST.Value, 'Not Set') as [StockType],
isnull(LSST.Value, 'Not Set') as [StockSubType],
SP.[SupplierID],
isnull(E.accountnum, 'Not Set'),
isnull(E.Company, 'Not Set'),
LD.LookupID ,
LD.Value as [Division],
isnull(min(SC.AdjustDate),'2000/01/01'),
isnull(sum(SC.Qty * SC.Ratio ),0)  as [QtyOnHand],
isnull(SUM(CASE WHEN SC.Qty <0 AND SC.AdjustDate BETWEEN @StartDate AND @DateFrom AND SC.DocType not in ('Stock Transfer') THEN (-SC.Qty * SC.Ratio )  ELSE 0 END),0)  as [QtyOutInPeriod],
@NoOfMonthsBack as [PeriodInMonths],
isnull(SUM(CASE WHEN SC.Qty <0 AND SC.AdjustDate BETWEEN @StartDate AND @DateFrom AND SC.DocType not in ('Stock Transfer') THEN (-SC.Qty * SC.Ratio )  ELSE 0 END)   / @NoOfMonthsBack ,0) as [AvgOutPerMonth],
isnull(count(SC.StockControlID),0) as [NoOfTransactions],
0 as [MonthsToStockOutage],
0 as [QtyOnWIP],
0 as [QtyToOrder],
STK.ReOrderLevel
FROM AccStock STK
CROSS JOIN (SELECT LookupID,Value FROM Lookup where class like 'Divisions') LD
LEFT JOIN (SELECT * FROM AccStockControl)  SC
ON STK.StockID = SC.StockID AND LD.LookupID = SC.DivisionID
LEFT JOIN (SELECT LookupID,Value FROM Lookup) LST
ON STK.StockType = LST.LookupID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup ) LSST
ON STK.SubTypeID = LSST.LinkLookupID
LEFT JOIN (SELECT StockID, DivisionID, max(SupplierID) as [SupplierID] FROM AccStockPrice  WHERE @DateFrom BETWEEN  ValidFrom AND ValidTo GROUP BY StockID, DivisionID) SP
ON STK.Stockid = SP.StockId AND LD.LookupID = SP.DivisionId
LEFT JOIN (SELECT EntityID, Accountnum, Company FROM Entity) E
ON SP.SupplierID = E.EntityID
WHERE isnull(AdjustDate,'2000/01/01') <= @DateFrom
AND isnull(STK.IsHidden,0) = 0
AND isnull(STK.IsTangible,0) = 1
AND Charindex( ',' + convert(varchar,isnull(LD.LookupID  ,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND LD.LookupID  IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex( ',' + convert(varchar,isnull(SC.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )
AND (Charindex(@FilterStockCode, STK.StockCode ) > 0 OR isnull(@FilterStockCode,'') = '' )
AND (Charindex(@FilterStockDescription,STK.StockDescription) > 0 OR isnull(@FilterStockDescription,'') = '' )
AND (Charindex( ',' + convert(varchar,STK.StockType) +',' , ',' + @FilterStockType + ',') > 0 OR isnull(@FilterStockType,'') = '' )
AND (Charindex( ',' + convert(varchar,STK.SubTypeID) +',' , ',' + @FilterStockSubType + ',') > 0 OR isnull(@FilterStockSubType,'') = '' )


GROUP BY STK.StockID, LD.LookupID ,STK.ReOrderLevel, STK.StockDescription, STK.StockCode , LST.Value, LSST.Value, LD.Value ,
SP.SupplierID, E.accountnum, E.Company, STK.Discontinued

UPDATE #ReorderRpt
SET MonthsToStockOutage = QtyOnHand / AvgOutPerMonth
WHERE AvgOutPerMonth >0

/************************************************************************************************************************/
--QUANTITY COLLECTION:

--Get quantity on Sales Orders (back-order)
UPDATE #ReorderRpt
SET QtyOnSO = isnull(SO.QtyOnSo ,0)
FROM #ReorderRpt RPT
LEFT JOIN (
SELECT
DD.StockID, isnull(DD.DivisionID, DM.DivisionID) as [DivisionID],
sum(isnull(DD.Qty,0) - isnull(DDN.Qty,0)) as [QtyOnSo]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID, StockID, Qty, DivisionID  FROM DEBTOR_DETAIL where isnull(ComponentOfLineID,0) = 0 ) DD
ON DM.DocID = DD.DocID
LEFT JOIN ( SELECT DN.DocID, isnull(DI.PreviousDocID, DN.PreviousDocID ) as [SODocID]
FROM DEBTOR_MASTER  DN
LEFT JOIN (SELECT DocID, PreviousDocID FROM DEBTOR_MASTER WHERE DocType = 'Invoice') DI
ON DN.PreviousDocID = DI.DocID
WHERE DN.DocType = 'Dispatch Note'
AND DN.DocStatus = 'Completed'
AND DN.DateCompleted <= @DateFrom
AND DN.PreviousDocID is not null) DN
ON DM.DocID = DN.SODocID
LEFT JOIN (SELECT DocID, StockID, Qty, DivisionID  FROM DEBTOR_DETAIL where isnull(ComponentOfLineID,0) = 0 ) DDN
ON DN.DocID = DDN.DocID AND DD.StockID = DDN.StockID AND isnull(DD.DivisionID, DM.DivisionID) = DDN.DivisionID
WHERE DM.DocType = 'Sales Order'
AND DM.DocStatus in ('Completed', 'Accepted')
AND DM.DateCompleted <= @DateFrom
AND DD.StockID > 0
GROUP BY DD.StockID, isnull(DD.DivisionID, DM.DivisionID)
)SO
ON RPT.StockID= SO.StockID AND RPT.DivisionID = SO.DivisionID

--Get quantity on Purchase Orders
UPDATE #ReorderRpt
SET QtyOnPO = isnull(PO.QtyOnPO ,0),
AvgDaysOnPO = isnull(PO.AvgDaysOnPO,0)
FROM #ReorderRpt RPT
LEFT JOIN (
SELECT
CD.StockID, isnull(CD.DivisionID, CM.DivisionID) as [DivisionID],
(sum(isnull(CD.Qty,0)) - sum(isnull(GRNN.Qty,0)) ) * SoldByToPurchasedByRatio as [QtyOnPO],
isnull(AVG(DateDiff(day,CM.DateCompleted,isnull(GRN.DateCompleted, @DateFrom))), STK.LeadTime ) as [AvgDaysOnPO]
FROM CREDITOR_MASTER CM
LEFT JOIN (SELECT DocID, StockID,  DivisionID, sum(Qty) as [Qty]  FROM CREDITOR_DETAIL where isnull(ComponentOfLineID,0) = 0 GROUP BY DocID, StockID,  DivisionID) CD
ON CM.DocID = CD.DocID
LEFT JOIN ( SELECT  GRN.DocID, isnull(SI.PreviousDocID, GRN.PreviousDocID ) as [PODocID], GRN.DateCompleted
FROM CREDITOR_MASTER  GRN
LEFT JOIN (SELECT DocID, PreviousDocID FROM CREDITOR_MASTER WHERE DocType = 'Supplier Invoice') SI
ON GRN.PreviousDocID = SI.DocID
WHERE GRN.DocType = 'Goods Received Note'
AND GRN.DocStatus = 'Completed'
AND GRN.DateCompleted <= @DateFrom  
AND GRN.PreviousDocID is not null
) GRN
ON CM.DocID = isnull(GRN.PODocID ,0)
LEFT JOIN (SELECT DocID, StockID, DivisionID, sum(Qty) as [Qty]  FROM CREDITOR_DETAIL where isnull(ComponentOfLineID,0) = 0 GROUP BY DocID, StockID, DivisionID ) GRNN
ON GRN.DocID = GRNN.DocID AND CD.StockID = GRNN.StockID AND isnull(CD.DivisionID, CM.Divisionid) = GRNN.DivisionID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio,  LeadTime  FROM AccStock) STK
ON CD.StockID = STK.STockID
WHERE CM.DocType = 'Purchase Order'
AND CM.DocStatus in ('Completed', 'Accepted')
AND CM.DateCompleted <= @DateFrom
AND CD.StockID > 0
GROUP BY CD.StockID, isnull(CD.DivisionID, CM.DivisionID) ,SoldByToPurchasedByRatio, STK.LeadTime
) PO
ON RPT.StockID = PO.StockID AND RPT.DivisionID = PO.DivisionID


--Get quantity on Jobs and Manufacturing (WIP)
UPDATE #ReorderRpt
SET QtyOnWIP = isnull(QtyOnWIP,0) +  isnull(Job.WIPQty,0 )
FROM #ReorderRpt RPT
LEFT JOIN (
SELECT
JS.StockID, isnull(JS.DivisionID, P.DivID ) as [DivisionID], Sum(Isnull(JS.Qty,0)) as [WIPQty]
From Projects P
LEFT JOIN (SELECT DociD, DocType FROM DEBTOR_MASTER ) DM
ON P.FromDocID = DM.DocID AND DM.DocType = 'Sales Order'
LEFT JOIN (SELECT * FROM Job_Stock ) JS
ON P.ProjectID = JS.DocID
WHERE P.isJob = 1
AND DM.DocID is null
AND ( isnull(P.DateCompleted,'2000/01/01') < @DateFrom OR isnull(P.IsComplete,0) = 0 )
AND P.DateAdded < @DateFrom
AND JS.LineID  is not null
GROUP BY JS.StockID, isnull(JS.DivisionID, P.DivID )
) JOB
ON RPT.StockID = JOB.StockID AND RPT.DivisionID = JOB.DivisionID

UPDATE #ReorderRpt
SET QtyOnWIP = isnull(QtyOnWIP,0) +  isnull(Manuf.WIPQty,0 )
FROM #ReorderRpt RPT
LEFT JOIN (
SELECT
JS.StockID,   P.DivisionID ,
Sum( CASE WHEN isnull(JS.ComponentOfLineID,0) = 0 THEN -  Isnull(JS.Qty,0) ELSE  Isnull(JS.Qty,0)  END )  as [WIPQty]
From AccMANUFACTURE  P
LEFT JOIN (SELECT DociD, DocType FROM DEBTOR_MASTER ) DM
ON P.RaisedByDocID  = DM.DocID AND P.RaisedByDocType = 'Sales Order'
LEFT JOIN (SELECT * FROM AccMANUFACTURE_MATERIALS  ) JS
ON P.ProjectID = JS.DocID
WHERE   DM.DocID is null
AND ( isnull(P.DateCompleted,'2000/01/01') < @DateFrom OR isnull(P.IsComplete,0) = 0 )
AND P.DateCreated  < @DateFrom
AND JS.LineID  is not null
GROUP BY JS.StockID,  P.DivisionID
) Manuf
ON RPT.StockID = Manuf.StockID AND RPT.DivisionID = Manuf.DivisionID

/************************************************************************************************************************/













--Create the temp table used to determine the movement speed ratios:
DECLARE @AvgofAvg as float

DECLARE @MoveSpeed as TABLE
(
SpeedType varchar(100),
QtyMin float,
QtyMax float,
MovementRank int
)


SET @AvgofAvg = (SELECT avg(AvgOutPerMonth  ) FROM #ReorderRpt WHERE isnull(AvgOutPerMonth,0) <> 0)

INSERT INTO @MoveSpeed(MovementRank,SpeedType,QtyMin,QtyMax)
SELECT 5,'Slow' , 0.0, @AvgofAvg * 0.2 UNION ALL
SELECT 4,'Medium' , @AvgofAvg *0.2, @AvgofAvg * 0.6 UNION ALL
SELECT 3,'Regular' , @AvgofAvg *0.6, @AvgofAvg * 1.4 UNION ALL
SELECT 2,'Fast' , @AvgofAvg *1.4, @AvgofAvg * 1.8 UNION ALL
SELECT 1,'Very Fast', @AvgofAvg *1.8, 999999999



UPDATE #ReorderRpt
SET MovementSpeed = MS.SpeedType, MovementRank = MS.MovementRank
FROM #ReorderRpt RPT
LEFT JOIN @MoveSpeed MS
ON isnull(RPT.AvgOutPerMonth ,0) BETWEEN MS.QtyMin AND MS.QtyMax

UPDATE #ReorderRpt
SET MovementSpeed = 'Dead', MovementRank = 6
WHERE isnull(QtyOutInPeriod,0) = 0

UPDATE #ReorderRpt
SET MovementSpeed = 'New' , MovementRank = 0
WHERE DateCreated BETWEEN Dateadd(month,-6, @DateFrom ) AND (@DateFrom )



/*********************************************************************************************
Formula for calculating "To Order" amount:

Quantity on hand,
less current sales,
less avg quantity used for the next x forcasting months,
plus qty already ordered,
less min reserve qty
= negative Qty To Order
*********************************************************************************************/

UPDATE #ReorderRpt
SET QtyToOrder = ceiling(-( isnull(QtyOnHand,0) - isnull(QtyOnSo,0) - isnull(QtyOnWIP,0)  - isnull((AvgOutPerMonth * @NoOfMonthsForward),0) + isnull(QtyOnPO,0) - isnull(MinStockLevel,0)))
WHERE (isnull(QtyOnHand,0) - isnull(QtyOnSo,0) - isnull(QtyOnWIP,0) - isnull((AvgOutPerMonth * @NoOfMonthsForward),0) + isnull(QtyOnPO,0) - isnull(MinStockLevel,0)) < 0



SELECT
convert(varchar,isnull(DivisionID,0)) + '#' + convert(varchar,isnull(SupplierID ,0))  + '#' + convert(varchar,RPT.StockID) + '#' + convert(varchar, isnull(RPT.QtyToOrder,0)) + '#' + 'MRP' as [ID],
@DateFrom as [Forecast From],
@DateTo as [Forecast To],
@NoOfMonthsForward as [Forcast Months],
RPT.DivisionID,
RPT.[Division],
RPT.DateCreated as [Date Created],
RPT.StockType as [Stock Type],
RPT.StockSubType as [Stock Sub Type],
RPT.StockCode as [Stock Code],
RPT.StockDescription as [Stock Description],
isnull(RPT.SupplierID,0) as [SupplierID],
isnull(RPT.SupplierAccount,'') as [Supplier Account],
isnull(RPT.Supplier,'') as [Supplier],
RPT.MovementRank as [Move Rank],
RPT.MovementSpeed as [Move Rate],
RPT.QtyOnHand as [Qty On Hand],
RPT.QtyOutInPeriod as [Qty Used Past 6 Months],
RPT.AvgOutPerMonth as [Avg. Monthly Usage],
RPT.MonthsToStockOutage as [Months To Stock Out],
RPT.AvgDaysOnPO as [Avg. Days On Purchase Order],
RPT.AvgDaysOnPO / 30.4375  as [Avg. Months On Purchase Order],
RPT.QtyOnPO as [Qty On Purchase Order],
RPT.QtyOnSO as [Qty On Sales Order],
RPT.QtyOnWIP as [Qty On WIP],
RPT.QtyToOrder as [Qty To Order]

FROM #ReorderRpt  RPT
ORDER BY MovementRank , AvgOutPerMonth desc


IF OBJECT_ID('tempdb..#ReorderRpt') IS NOT NULL
DROP TABLE #ReorderRpt


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO