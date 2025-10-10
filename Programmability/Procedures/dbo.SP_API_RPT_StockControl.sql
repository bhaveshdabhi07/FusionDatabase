SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_StockControl]
(
@UserID bigint, @DateFrom datetime, @DateTo datetime,
@FilterDivsionIDs varchar(8000) = '',
@FilterReportHeading varchar(8000) = '',
@FilterStockCode varchar(8000) ='',
@FilterStockDescription varchar(8000) ='',
@FilterStockType varchar(8000) ='',
@FilterStockSubType varchar(8000) ='',
@FilterContainerIDs varchar(8000)  = '',
@FilterBinIDs varchar(8000)  = '',
@GLFrom bigint = 0,
@GLTo bigint = 0,
@FilterLocationIDs varchar(MAX),
@IsHidden BIT = NULL,
@IsHideZero BIT = 0
)
AS

--Created by : Hal Fynn
--Created date : 2019/09/06 14:30
--Last modified by : Johan Beukes
--Last modified : 2025/08/26
--comment: Removed Manufacturing qty needed as per ticket 93215

/*
DECLARE @UserID as int = 1
DECLARE @DateFrom as datetime = '2019/01/01'
DECLARE @DateTo as datetime = getdate()
DECLARE @FilterDivsionIDs varchar(8000) = '1'
DECLARE @FilterContainerIDs varchar(8000)  = ''
DECLARE @FilterReportHeading varchar(8000) = ''
DECLARE @FilterStockCode varchar(8000) =''
DECLARE @FilterStockDescription varchar(8000) =''
DECLARE @FilterStockType varchar(8000) ='103'
DECLARE @FilterStockSubType varchar(8000) =''
*/




SET NOCOUNT ON
SET ANSI_WARNINGS OFF

IF OBJECT_ID('tempdb..#StockCount') IS NOT NULL DROP TABLE #StockCount

DECLARE @Value AS BIGINT 
IF @IsHideZero = 1
	BEGIN
		SET @Value = 0
	END
ELSE
	BEGIN
		SET @Value = -999999999999999
	END

CREATE Table #StockCount
(
DateCompleted datetime,
DivisionID int,
LineID Bigint,
DocID Bigint,
DocType Varchar(500),
DocNo bigint,
EntityID int,
StockID Bigint,
ContainerID int,
ProjectID int,
StockBatchID bigint,
SerialNumber varchar(255),
QtyOnDoc float,
QtyInContainer float,
QtyOnSalesOrder float,
QtyNeededForManufacture float,
QtyAvailable float,
QtyOnPurchaseOrder float,
QtyBeingManufactured float,
SplitQty float,
SplitLength float,
SplitWidth float,
SplitHeight FLOAT,
Bin Varchar(8000)
)


--Get Sales Order quantities
INSERT INTO #StockCount (DateCompleted,DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID,ProjectID,StockBatchID,SerialNumber,QtyOnSalesOrder, QtyAvailable, SplitQty,SplitLength, SplitWidth, SplitHeight, QtyOnDoc )
SELECT DM.DateCompleted, isnull(DD.DivisionID, DM.DivisionID), DD.LineID, DM.DocID, DM.DocType, DM.DocNo, DM.EntityID , StockID, DD.ContainerID, isnull(DD.ProjectID, DM.ProjectID) as [ProjectID],DD.StockBatchID, DD.SerialNumber,  Qty, - Qty as [QtyAvailable], SplitQty,SplitLength, SplitWidth, SplitHeight, Qty
FROM DEBTOR_MASTER DM
LEFT JOIN DEBTOR_DETAIL DD
ON DM.DocID = DD.DocID
WHERE DM.DocType = 'Sales Order'
AND DM.DocStatus in ( 'Accepted', 'Completed')
AND DM.DateCompleted <= @DateTo
AND isnull(DM.Archived,0) = 0
AND DD.StockID > 0
AND isnull(DD.ComponentOfLineID,0) = 0

--Less linked dispatch note and job quantities
INSERT INTO #StockCount (DateCompleted,DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID,ProjectID,StockBatchID,SerialNumber,QtyOnSalesOrder,QtyAvailable,  SplitQty,SplitLength, SplitWidth, SplitHeight,QtyOnDoc,Bin)
SELECT SC.AdjustDate , SC.DivisionID, SC.LineID, SC.DocID, SC.DocType, isnull(DM.DocNo, SC.DocID) as [DocNo],  DM.EntityID , SC.StockID, SC.ContainerID, isnull(SC.ProjectID, DM.ProjectID) as [ProjectID], SC.StockBatchID, SC.SerialNumber, (SC.Qty * SC.Ratio)  as [QtyOnSalesOrder], -(SC.Qty * SC.Ratio)  as [QtyAvailable],  SplitQty,SC.[Length], SC.[Width], SC.[Height], 0, LLB.Value AS [Bin]
FROM AccStockControl SC
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM DEBTOR_MASTER) DM
ON SC.DocID = DM.DocID AND SC.DocType = DM.DocType
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM DEBTOR_MASTER) DMi
ON isnull(DM.PreviousDocID,0) = DMi.DocID
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM DEBTOR_MASTER) DMii
ON isnull(DMi.PreviousDocID,0) = DMii.DocID
LEFT JOIN AccStockControlBin AS SCB
ON SCB.StockControlID = SC.StockControlID
LEFT JOIN linklookUp AS LLB
ON SCB.BinId = LLB.LinkLookupID
WHERE  SC.AdjustDate  <= @DateTo
AND SC.DocType in ('Dispatch Note')
AND isnull(DM.PreviousDocID ,0) > 0
AND isnull(DM.Archived,0) = 0
AND (isnull(DMi.DocType,'') = 'Sales Order' OR isnull(DMii.DocType,'') = 'Sales Order')
AND (Charindex(isnull(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR isnull(@FilterBinIDs,'') = '')

INSERT INTO #StockCount (DateCompleted,DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID,ProjectID,StockBatchID,SerialNumber,QtyOnSalesOrder,QtyAvailable,  SplitQty,SplitLength, SplitWidth, SplitHeight,QtyOnDoc,Bin)
SELECT
SC.AdjustDate ,
SC.DivisionID,
SC.LineID,
SC.DocID,
SC.DocType,
isnull(DM.DocNo, SC.DocID) as [DocNo],
DM.EntityID ,
SC.StockID,
SC.ContainerID,
isnull(SC.ProjectID, DM.ProjectID) as [ProjectID],
SC.StockBatchID,
SC.SerialNumber,
(SC.Qty * SC.Ratio)  as [QtyOnSalesOrder],
-(SC.Qty * SC.Ratio)  as [QtyAvailable],
SC.SplitQty,
ISNULL(SC.[Length],0) as [Length],
ISNULL(SC.[Width],0) as [Width],
ISNULL(SC.[Height],0) as [Height],
0,
LLB.Value AS [Bin]
FROM AccStockControl SC
LEFT JOIN (SELECT ProjectID, Archived FROM Projects) P
ON SC.DocID = P.ProjectID
LEFT JOIN COST_ESTIMATE_DETAIL CED
ON ISNULL(CED.ProjectID,0) = P.ProjectID AND SC.StockID = CED.StockID
LEFT JOIN COST_ESTIMATE_MASTER CEM
ON CEM.DocID = CED.DocID OR CEM.ProjectID = P.ProjectID
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID , CEDocID FROM DEBTOR_MASTER) DM
ON CEM.DocID = DM.CEDocID
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID , CEDocID FROM DEBTOR_MASTER) DMi
ON isnull(DM.PreviousDocID,0) = DMi.DocID
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID , CEDocID FROM DEBTOR_MASTER) DMii
ON isnull(DMi.PreviousDocID,0) = DMii.DocID
LEFT JOIN AccStockControlBin AS SCB
ON SCB.StockControlID = SC.StockControlID
LEFT JOIN linklookUp AS LLB
ON SCB.BinId = LLB.LinkLookupID
WHERE SC.AdjustDate  <= @DateTo
AND SC.DocType in ('Job')
AND isnull(DM.Archived,0) = 0
AND (ISNULL(DM.DocType,'') = 'Sales Order' OR isnull(DMi.DocType,'') = 'Sales Order' OR isnull(DMii.DocType,'') = 'Sales Order')
AND (Charindex(isnull(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR isnull(@FilterBinIDs,'') = '')
--Get Purchase Order quantities
INSERT INTO #StockCount (DateCompleted,DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID,ProjectID,StockBatchID,SerialNumber,QtyOnPurchaseOrder,  SplitQty,SplitLength, SplitWidth, SplitHeight, QtyOnDoc )
SELECT DM.DateCompleted, isnull(DD.DivisionID, DM.DivisionID), DD.LineID, DM.DocID, DM.DocType, DocNo, DM.EntityID , DD.StockID, ContainerID, isnull(DD.ProjectID, DM.ProjectID) as [ProjectID],DD.StockBatchID, DD.SerialNumber,  Qty * STK.SoldByToPurchasedByRatio , SplitQty,SplitLength, SplitWidth, SplitHeight, DD.Qty
FROM CREDITOR_MASTER DM
LEFT JOIN CREDITOR_DETAIL DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio  FROM AccStock) STK
ON DD.StockID = STK.StockID
WHERE DM.DocType = 'Purchase Order'
AND DM.DocStatus in ( 'Completed')
AND DM.DateCompleted <= @DateTo
AND isnull(DM.Archived,0) = 0
AND DD.StockID > 0
AND isnull(DD.ComponentOfLineID,0) = 0

--Less Goods Received Note quantities
INSERT INTO #StockCount (DateCompleted,DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID,ProjectID,StockBatchID,SerialNumber,QtyOnPurchaseOrder,  SplitQty,SplitLength, SplitWidth, SplitHeight, QtyOnDoc, Bin )
SELECT SC.AdjustDate , SC.DivisionID, sc.LineID, sc.DocID, sc.DocType, DM.DocNo, DM.EntityID , SC.StockID, SC.ContainerID, isnull(SC.ProjectID, DM.ProjectID) as [ProjectID],SC.StockBatchID, sc.SerialNumber,  - (Qty * SC.Ratio) , SplitQty,sc.Length, sc.Width, sc.Height,0, LLB.Value AS [Bin]
FROM AccStockControl SC
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DM
ON SC.DocID = DM.DocID AND SC.DocType = DM.DocType
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DMi
ON isnull(DM.PreviousDocID,0) = DMi.DocID
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID, PreviousDocID FROM CREDITOR_MASTER) DMii
ON isnull(DMi.PreviousDocID,0) = DMii.DocID
LEFT JOIN AccStockControlBin AS SCB
ON SCB.StockControlID = SC.StockControlID
LEFT JOIN linklookUp AS LLB
ON SCB.BinId = LLB.LinkLookupID

WHERE  SC.AdjustDate  <= @DateTo
AND SC.DocType = 'Goods Received Note'
AND isnull(DM.PreviousDocID ,0) > 0
AND isnull(DM.Archived,0) = 0
AND (isnull(DMi.DocType,'') = 'Purchase Order' OR isnull(DMii.DocType,'') = 'Purchase Order')
AND (Charindex(isnull(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR isnull(@FilterBinIDs,'') = '')


--Get Manufacturing Job quantities needed
INSERT INTO #StockCount (DateCompleted, DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ProjectID,StockBatchID,SerialNumber, SplitQty,SplitLength, SplitWidth, SplitHeight,ContainerID,QtyNeededForManufacture,QtyBeingManufactured, QtyAvailable ,QtyOnDoc )
SELECT DM.DateCreated, DM.DivisionID, DD.LineID, DM.DocID, 'Manufacturing', DM.DocID, DM.EntityID , DD.StockID,  DM.ProjectID ,SC.StockBatchID, DD.SerialNo  ,  SplitQty,SplitLength, SplitWidth, SplitHeight,
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN DD.FromContainerID ELSE DD.ToContainerID  END as [ContainerID],
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN DD.Qty END as [QtyNeededForManufacture],
CASE WHEN  isnull(ComponentOfLineID,0) = 0 THEN DD.Qty END as [QtyBeingManufactured],
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN - DD.Qty END as [QtyAvailable],
DD.Qty
FROM AccMANUFACTURE  DM
LEFT JOIN (SELECT * FROM AccMANUFACTURE_MATERIALS)   DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT LineID,StockbatchID FROM AccStockControl WHERE DocType = 'Manufacturing' AND StockbatchID IS NOT NULL) SC
ON SC.LineID = DD.LineID
WHERE
DM.DateCreated  <= @DateTo
AND isnull(DM.Archived,0) = 0


--Get Manufacturing Job quantities completed (do not uses AccStockControl as variances between planned and actual may exist).
INSERT INTO #StockCount (DateCompleted, DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ProjectID,StockBatchID,SerialNumber, SplitQty,SplitLength, SplitWidth, SplitHeight,ContainerID,QtyNeededForManufacture,QtyBeingManufactured,QtyAvailable,QtyOnDoc )
SELECT DM.DateCompleted, DM.DivisionID, DD.LineID, DM.DocID, 'Manufacturing', DM.DocID, DM.EntityID , DD.StockID,  DM.ProjectID ,SC.StockBatchID, DD.SerialNo  ,  SplitQty,SplitLength, SplitWidth, SplitHeight,
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN DD.FromContainerID ELSE DD.ToContainerID  END as [ContainerID],
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN - DD.Qty END as [QtyNeededForManufacture],
CASE WHEN  isnull(ComponentOfLineID,0) = 0 THEN - DD.Qty END as [QtyBeingManufactured],
CASE WHEN  isnull(ComponentOfLineID,0) > 0 THEN  DD.Qty END as [QtyAvailable],
DD.Qty
FROM AccMANUFACTURE  DM
LEFT JOIN (SELECT * FROM AccMANUFACTURE_MATERIALS)   DD
ON DM.DocID = DD.DocID
LEFT JOIN (SELECT LineID,StockbatchID FROM AccStockControl WHERE DocType = 'Manufacturing' AND StockbatchID IS NOT NULL) SC
ON SC.LineID = DD.LineID
WHERE
DM.DateCompleted   <= @DateTo
AND isnull(DM.Archived,0) = 0
AND DM.Completed = 1 --Updated By Vishal on 11/07/2025 --AND DM.IsComplete = 1


--Get actual movement quantities
INSERT INTO #StockCount (DateCompleted, DivisionID,LineID, Docid, DocType, DocNo, EntityID, StockID,ContainerID, SC.ProjectID,StockBatchID,SerialNumber, QtyInContainer, QtyAvailable, SplitQty,SplitLength, SplitWidth, SplitHeight, QtyOnDoc, Bin)
SELECT SC.AdjustDate ,  SC.DivisionID, SC.LineID, SC.DocID, SC.DocType, isnull(DM.DocNo, SC.DocID) as [DocNo],  DM.EntityID , SC.StockID, SC.ContainerID, isnull(SC.ProjectID, DM.ProjectID) as [ProjectID], SC.StockBatchID, SC.SerialNumber, (SC.Qty * SC.Ratio)  as [QtyInContainer],  (SC.Qty * SC.Ratio)  as [QtyAvailable], SplitQty,SC.[Length], SC.[Width], SC.[Height],(SC.Qty * SC.Ratio), LLB.Value AS [Bin]
FROM AccStockControl SC
LEFT JOIN (SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID FROM DEBTOR_MASTER
   UNION ALL
   SELECT DocID, DocType, DocNo, Archived, EntityID, ProjectID FROM CREDITOR_MASTER
   UNION ALL
   SELECT DocID, DocType, DocNo, 0 as [Archived], ClientID, ProjectID FROM EXPENDITURE_MASTER
   UNION ALL
   SELECT DocID, DocType, DocNo, 0 as [Archived], NULL ClientID, NULL AS ProjectID FROM ASSEMBLY_MASTER
) DM
ON SC.DocID = DM.DocID AND SC.DocType = DM.DocType

LEFT JOIN AccStockControlBin AS SCB
ON SCB.StockControlID = SC.StockControlID
LEFT JOIN linklookUp AS LLB
ON SCB.BinId = LLB.LinkLookupID

WHERE  SC.AdjustDate  <= @DateTo
AND isnull(DM.Archived,0) = 0
AND (Charindex(isnull(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR isnull(@FilterBinIDs,'') = '')

--Mark balance brought forward:
UPDATE #StockCount
SET LineID = 0, DocID =0, DocType = 'Balance brought forward', DateCompleted =@DateFrom, DocNo = Null, QtyOnDoc = 0
WHERE  DateCompleted < @DateFrom

--Final Report:
SELECT * FROM (
SELECT
'0#' + convert(varchar,S.DocID) + '#' + S.DocType as [ID],
S.DivisionID,
LD.Value as [Division],
S.DateCompleted as [Date],
S.DocType as [Doc. Type],
left('00000000', 8- len((ISNULL(s.DocNo, ISNULL(S.DocID,0)))) ) + convert(varchar,(ISNULL(s.DocNo, ISNULL(S.DocID,0)) ))  as [Doc. No.],
convert(varchar,(S.DateCompleted),111) + ' - ' + S.DocType + ' ' + left('00000000', 8- len((ISNULL(s.DocNo, ISNULL(S.DocID,0)) ))) + convert(varchar,(ISNULL(s.DocNo, ISNULL(S.DocID,0)) ))  as [Doc. Full Description],
isnull(GC.ReportHeading,'OTHER') as [GL Report Heading],
isnull(convert(varchar,GC.GLCode), 'Not Set') as [GL Code],
isnull(STK.JournalID,0) as [GLCategoryID],
isnull(LGL.Value , 'NOT SET') as [GL Name],
isnull(STK.StockID,0) as [StockID],
isnull(STK.StockCode,'') as [Stock Code],
isnull(STK.StockDescription,'') as [Stock Description],
isnull(STK.Barcode,'') as [Barcode],
isnull(LST.Value, 'Not Set') as [Stock Type],
isnull(LSST.Value, 'Not Set') as [Stock Sub Type],
isnull(LLC.Value, 'Not Set') as [Container],
isnull(SB.BatchNumber,'None') as [Batch No.],
SB.ExpiryDate as [Expiry Date],
rtrim(isnull(S.SerialNumber,'None')) as [Serial No.],
isnull(LUOM.Value,'Each') as [U.O.M.],
CASE WHEN STK.IsSplittable = 1 THEN sum(isnull(S.SplitQty,0)) ELSE null END as [Pieces],
convert(varchar,round(isnull(S.SplitLength,STK.[Length]) ,4)) +'m x ' + convert(varchar,round(isnull(S.SplitWidth,STK.[Width]),4)) + 'm x ' + convert(varchar,round(isnull(S.SplitHeight,STK.[Height]),4))   +'m'  as [Dimensions],
sum(isnull(QtyOnDoc,0)) as [Qty On Doc.],
sum(isnull(QtyInContainer,0)) as [Qty On Hand],
sum(isnull(QtyOnSalesOrder,0)) as [Qty On Sales Order],
sum(isnull(QtyNeededForManufacture,0)) as [Qty Needed For Manufacturing],
sum(isnull(QtyAvailable,0)) as [Qty Available],
sum(isnull(QtyOnPurchaseOrder,0)) as [Qty On Purchase Order],
sum(isnull(QtyBeingManufactured,0)) as [Qty Being Manufactured],
isnull(s.Bin, '') AS [Bin]
FROM #StockCount S
LEFT JOIN (SELECT StockID, StockCode, StockDescription, Barcode, JournalID, StockType, SubTypeID, SoldBy, IsSplittable, SplitType,
isnull(Length,0) /1000 as [Length], isnull(Width,0) / 100 as [Width],  isnull(Height,0)/1000 as [Height], IsTangible , IsHidden
FROM AccStock) STK
ON S.Stockid = STK.Stockid
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LUOM
ON STK.SoldBy = LUOM.LookupID
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LST
ON STK.StockType = LST.LookupID
LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LSST
ON STK.SubTypeID = LSST.LinkLookupID
LEFT JOIN (SELECT LinkLookupID, Value, LocationID, LinkedTo  FROM LinkLookup ) LLC
ON S.ContainerID = LLC.LinkLookupID
LEFT JOIN (SELECT * FROM AccGLCode WHERE GLType = 'ASSET') GC
ON (S.DivisionID = GC.Divisionid OR GC.Divisionid = 0) and STK.JournalID = GC.GLCategoryid
LEFT JOIN ( SELECT LookupID, upper(Value) as [Value] FROM Lookup
UNION ALL
SELECT -4, 'INVENTORY') LGL
ON STK.JournalID = LGL.LookupID
LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects )P
ON S.ProjectID = P.ProjectID
LEFT JOIN [Lookup] LD
ON S.DivisionID = LD.LookupID
LEFT JOIN (SELECT * FROM AccStockBatch ) SB
ON S.StockBatchID = SB.StockBatchID
WHERE
STK.IsTangible = 1
AND isnull(IsHidden,0) IN (0, @IsHidden)
AND S.DateCompleted  <= @DateTo
AND ((@FilterLocationIDs='') OR Charindex( ',' + convert(varchar,isnull(LLC.LocationID,0)) +',' , ',' + @FilterLocationIDs + ','  ) > 0)
AND Charindex( ',' + convert(varchar,isnull(LLC.LinkedTo,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
AND LLC.LinkedTo IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (Charindex( ',' + convert(varchar,isnull(S.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )
AND (Charindex(GC.ReportHeading ,@FilterReportHeading) > 0 OR isnull(@FilterReportHeading,'') = '' )
AND (Charindex(@FilterStockCode, STK.StockCode) > 0 OR isnull(@FilterStockCode,'') = '' )
AND (Charindex(@FilterStockDescription, STK.StockDescription ) > 0 OR isnull(@FilterStockDescription,'') = '' )
AND (Charindex( ',' + convert(varchar,STK.StockType) +',' , ',' + @FilterStockType + ',') > 0 OR isnull(@FilterStockType,'') = '' )
AND (Charindex( ',' + convert(varchar,STK.SubTypeID) +',' , ',' + @FilterStockSubType + ',') > 0 OR isnull(@FilterStockSubType,'') = '' )
GROUP BY
S.DocID,
S.DocType,
S.DocNo,
S.DivisionID,
LD.value,
S.DateCompleted,
GC.ReportHeading,
GC.GLCode,
STK.JournalID,
LGL.Value,
STK.StockID,
STK.StockCode,
STK.StockDescription,
STK.Barcode,
LST.Value,
LSST.Value,
LLC.Value,
SB.BatchNumber,
SB.ExpiryDate,
S.SerialNumber,
LUOM.Value ,
STK.IsSplittable,
S.SplitLength,
S.SplitWidth,
S.SplitHeight,
STK.Length,
STK.Width,
STK.Height,
S.Bin
) t WHERE isnull(CAST([Qty On Hand] AS FLOAT),0) NOT IN ( @Value)
ORDER BY [Doc. Full Description], StockID
GO