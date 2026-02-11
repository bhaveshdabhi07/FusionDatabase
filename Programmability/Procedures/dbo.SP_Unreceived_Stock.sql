SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[SP_Unreceived_Stock]
(
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@Barcode varchar(max),
@StockCode varchar(max),
@Reference  varchar(max),
@StockTypeID int,
@Divisions  nvarchar(max),
@Containers  nvarchar(max),
@ShipContainer varchar(max),
@Suppliers  nvarchar(max),
@FromCreatedDate datetime,
@ToCreatedDate datetime,
@FromDocDate datetime,
@ToDocDate datetime
)

AS

--Created by		:	Hal Fynn
--Created date		:	2017/09/12 16:47
--Last modified by	:	Bhavesh Dabhi
--Last modified		:	2018/06/24 09:45
--Comment           :   Merged the filer of POnumber with Barcode
/*
DECLARE @Barcode as  varchar(255)
DECLARE @StockCode as  varchar(500)
DECLARE @StockDescription as   varchar(6000)
DECLARE @Reference as  varchar(1000)
DECLARE @DivisionID  as  int
DECLARE @ContainerID as  int
DECLARE @ShipContainer as varchar(255)
*/


if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

Declare @Count int=0


Declare @StockList Table
(
LineID bigint,
[RowCount] int,
DocID bigint,
StockID bigint,
StockCode varchar(5000),
StockDescription varchar(5000),
Barcode varchar(5000),
StockTypeID int,
Comments varchar(max),
ShipContainer varchar(5000),
ShipIndentNo varchar(5000),
SealNo varchar(5000),
IntoContainerID int,
IntoContainer varchar(5000),
Supplier varchar(5000),
PODocNo bigint,
Ref varchar(5000),
DocumentDate datetime,
DeliveryDate datetime,
Unit  varchar(5000),
QtyOnPO  varchar(5000),
QtyReceived  varchar(5000),
Variance  varchar(5000),
SupplierName  varchar(5000),
QuoteCompany  varchar(5000),
QuoteNo  bigint,
JobNo varchar(5000),
JobStatus varchar(5000),
JobStatusColor varchar(5000),
IsMachine bit,
EntityID int,
EntityContactID int,
ContactName varchar(5000),
POQty float,
MachineCount int,
RequiresScaning bit,
DateCreated datetime,
DocDate datetime
)

INSERT INTO @StockList
SELECT 
	MAX(A.LineID) AS [LineID],
	0,
	MAX(A.DocID) as [DocID],
	A.StockID,
	A.StockCode,
	A.StockDescription,
	A.Barcode AS [Barcode],
	A.StockType as StockTypeID,
	MAX(A.Comments) AS [Comments],
	[ShipContainer],
	[ShipIndentNo],
	[SealNo],
	[A].[IntoContainerID],
	[A].[IntoContainer],
	A.Company AS [Supplier],
	MAX(A.DocNo) AS [PODocNo],
	MAX(A.Ref) AS [Ref],
	MIN(A.DateCompleted) AS [DocumentDate],
	MAX(A.DeliveryDate) AS [DeliveryDate],
	[A].[Unit],
	FORMAT(SUM([A].[Qty Expected]), 'N3') + ' ' + A.[Unit] AS [QtyOnPO],
	FORMAT(SUM([A].[Received]), 'N3') + ' ' + A.[Unit] AS [QtyReceived],
	convert(varchar,Cast(SUM([A].[Qty Expected]) - SUM([A].[Received]) as money),1) + ' ' + A.[Unit] AS [Variance],
	A.Company as SupplierName,
	A.QuoteCompany,
	A.QuoteNo,
	A.JobNo,
	A.JobStatus,
	A.JobStatusColor,
	A.IsMachine,
	A.EntityID,
	A.EntityContactID,
	A.ContactName,
	Cast(SUM([A].[Qty Expected]) as float) as POQty,
	(select COUNT(*) from MachineDetails where POLineID = MAX(A.LineID)) as MachineCount,
	A.RequiresScanning,
	A.DateCreated,
	A.DocDate
	FROM 
		(
		SELECT 
			DD.LineID,
			DD.DocID,
			DD.Stockid,
			DD.StockCode,
			STK.StockType,
			STK.IsMachine,
			STK.RequiresScanning,
			SHPC.ContainerNo as [ShipContainer],
			SHPC.IndentNumber as [ShipIndentNo],
			SHPC.SealNumber as [SealNo],
			DD.StockDescription,
			DD.Comments,
			E.EntityID as SupplierID,
			E.Company,
			DM.DocNo, 
			DM.DateCompleted, 
			DM.DeliveryDate,
			LP.Value AS [Unit],
			DD.Qty AS [Qty Expected],
			ISNULL(CD.Qty,0)  AS [Received],
			ISNULL(DD.DivisionID, DM.DivisionID) AS [DivisionID],
			DD.ContainerID as IntoContainerID,
			LL.Value AS [IntoContainer],
			DD.ContainerID,
			DM.ClientPO  AS [Ref], 
			DM.DocType,
			DM.PreviousDocID,
			STK.Barcode,
			CE.Company as QuoteCompany,
			CE.EntityID,
			CEM.DocID as QuoteNo,
			CAST(p.ProjectID as varchar(50)) as JobNo,
			PS.Value as JobStatus,
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = P.ProjectStateID),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = P.ProjectStateID),'#000000')) as JobStatusColor,
			CEC.EntityContactID,
			CEC.ContactName,
			DM.DateCreated,
			DM.DateCompleted as DocDate
		FROM CREDITOR_DETAIL DD
		LEFT JOIN (SELECT DocID, DocType, DocNo, EntityID, DateCompleted, DeliveryDate, DivisionID, PreviousDocID, ClientPO,CEDocID,DateCreated FROM CREDITOR_MASTER)DM
			ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT DocID, DocNo, DocType, ClientPO, PreviousDocID FROM CREDITOR_MASTER WHERE DocType = ('Goods Received Note')) CM 
			ON DM.PreviousDocID = CM.DocID OR CM.PreviousDocID = DM.DocID OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID) OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID))
		LEFT JOIN (SELECT  DocID, StockID, sum(Qty) as [Qty] FROM CREDITOR_DETAIL GROUP BY DocID, StockID) CD
			ON CM.DocID = CD.DocID AND  DD.StockID = CD.StockID
		LEFT JOIN (SELECT StockID, IsTangible,IsMachine, PurchasedBy, Barcode,StockType,RequiresScanning FROM AccStock) STK
			ON DD.StockID = STK.StockID 
		LEFT JOIN (SELECT DocID, EntityID,AttentionOf FROM COST_ESTIMATE_MASTER) CEM
			ON DM.CEDocID = CEM.DocID 
		LEFT JOIN (SELECT ProjectID, ProjectStateID,CEDocID FROM Projects) p
			ON CEM.DocID = p.CEDocID 
		LEFT JOIN Lookup PS
			ON p.ProjectStateID = PS.LookupID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) CE
			ON CEM.EntityID = CE.EntityID
		LEFT JOIN (SELECT EntityContactID,FirstName + ' ' + Surname as ContactName FROM EntityContact) CEC
			ON CEM.AttentionOf = CEC.EntityContactID
		LEFT JOIN Lookup LP
			ON STK.PurchasedBy = LP.LookupID 
		LEFT JOIN (SELECT EntityID, Company FROM Entity) E
			ON DM.EntityID = E.EntityID
		LEFT JOIN LinkLookup LL 
			ON DD.ContainerID = LL.LinkLookupID 
		LEFT JOIN (SELECT * FROM SHIPPING_CONTAINER ) SHPC
			ON DD.ShippingDocID = ShPC.ShippingContainerID 
		WHERE DM.DocType = ('Purchase Order')
			AND STK.IsTangible = 1 
		) A
WHERE 
(@Barcode IS NULL OR isnull(A.Barcode,'')  like '%' + isnull(@Barcode,'') + '%' OR isnull(CAST(A.DocNo as nvarchar(Max)),'')  like '%' + isnull(@Barcode,'') + '%')
AND
(@StockCode IS NULL OR isnull(A.StockCode,'') like '%' + isnull(@StockCode,'') + '%' OR isnull(A.StockDescription,'') like '%' + isnull(@StockCode,'') + '%')
AND
(@ShipContainer IS NULL OR isnull(A.ShipContainer,'') like '%' + isnull(@ShipContainer,'') + '%' OR isnull(A.ShipIndentNo,'') like '%' + isnull(@ShipContainer,'') + '%' OR isnull(A.SealNo,'') like '%' + isnull(@ShipContainer,'') + '%')
AND
(@Reference IS NULL OR isnull(A.Ref,'') like '%' + isnull(@Reference ,'') + '%')
AND 
(@Divisions IS NULL OR CharIndex(',' + convert(varchar,A.DivisionID) +',' ,  ',' + @Divisions + ',') > 0)
AND 
(@Suppliers IS NULL OR CharIndex(',' + convert(varchar,A.SupplierID) +',' ,  ',' + @Suppliers + ',') > 0)
AND
(@Containers IS NULL OR CharIndex(',' + convert(varchar,A.ContainerID) +',' ,  ',' + @Containers + ',') > 0)
AND
(@StockTypeID IS NULL OR A.StockType = @StockTypeID)
AND
(@FromCreatedDate IS NULL OR A.DateCreated >= @FromCreatedDate)
AND
(@ToCreatedDate IS NULL OR A.DateCreated < @ToCreatedDate)
AND
(@FromDocDate IS NULL OR A.DateCompleted >= @FromDocDate)
AND
(@ToDocDate IS NULL OR A.DateCompleted < @ToDocDate)
GROUP BY A.StockId, A.StockCode, A.StockDescription,A.IsMachine,A.RequiresScanning, A.Company, A.Unit,A.IntoContainerID, A.[IntoContainer],A.StockType, A.[Barcode],	[ShipContainer],[ShipIndentNo],	[SealNo],A.QuoteCompany,A.QuoteNo,A.JobNo,A.JobStatus,A.JobStatusColor,A.EntityID,A.EntityContactID, A.ContactName,A.DateCreated,A.DocDate
HAVING ROUND(SUM([A].[Qty Expected]), 2) - ROUND(SUM([A].[Received]), 2) > 0

set @Count = (select COUNT(LineID) from @StockList)

update @StockList
set [RowCount] = @Count


select * from @StockList B
ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.PODocNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.PODocNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Barcode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Barcode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.StockCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.StockCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.StockDescription END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.StockDescription END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.IntoContainer END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.IntoContainer END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.LineID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.LineID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.QtyOnPO END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.QtyOnPO END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.QtyReceived END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.QtyReceived END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.LineID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.LineID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.Variance END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.Variance END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.LineID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.LineID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.ShipContainer END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.ShipContainer END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ShipIndentNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ShipIndentNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.SealNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.SealNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.SupplierName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.SupplierName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.QuoteCompany END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.QuoteCompany END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.QuoteNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.QuoteNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.JobNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.JobNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.JobStatus END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.JobStatus END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.DocDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.DocDate END desc
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='SRStockType' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='SRStockType' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
UPPER(SL.Status) as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
(select LookupID as StatusID,0 as Count,[Value] as Status,0 as Value from Lookup where Class = 'StockType') SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN 
(Select Count(stklist.LineID) as Count
,stklist.StockTypeID as Status 
from @StockList stklist
Group by stklist.StockTypeID)
 SLCOUNT
 ON SL.StatusID=SLCOUNT.Status
order by SVC.Position
GO