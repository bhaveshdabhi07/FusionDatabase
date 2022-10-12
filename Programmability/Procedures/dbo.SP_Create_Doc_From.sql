SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Create_Doc_From] (@FromDocID bigint, @FromDocType varchar(100), @DocTypeToCreate varchar(100), @ExcludeComponents bit, @ExcludeMainItems bit, @AdjustQtyFromPreviousDoc bit, @SetDocStatus  varchar(100), @AutoAllocateSN bit)  AS

--Created by:			Hal Fynn
--Created date:			2018/11/07 16:12
--Last modified by:		Hal Fynn
--Created date:			2019/08/05 22:04

/*
DECLARE @FromDocID bigint = 19043
DECLARE @FromDocType varchar(100) = 'Sales Order'
DECLARE @DocTypeToCreate varchar(100) = 'Dispatch Note'
DECLARE @ExcludeComponents bit = 1
DECLARE @ExcludeMainItems bit= 0
DECLARE @AdjustQtyFromPreviousDoc bit = 1
DECLARE @SetDocStatus  varchar(100) = 'Completed'
DECLARE @AutoAllocateSN bit = 1
*/


DECLARE @Errors  as Table
(
Error varchar(8000),
NewDocID Bigint
)

DECLARE @TempMaster as Table
(
CreatedBy int, 
DateCreated datetime, 
DateCompleted datetime, 
EntityID bigint, 
DocType varchar(100),
DocStatus varchar(100),
Memo varchar(8000), 
PreviousDocID bigint, 
SalesRepID int, 
ClientPo varchar(4000), 
LastUpdated datetime, 
ProjectID bigint, 
ETA datetime, 
DivisionID int,   
Delivery bit, 
Courier int, 
Address varchar(1000), 
City varchar(1000), 
Region varchar(1000), 
Country varchar(1000), 
Code varchar(10), 
Currency varchar(50), 
Roe float, 
TaxTypeID int, 
Tax float, 
DocNo bigint, 
RuleID int, 
AttentionOf int,
DeliveryAddressID int, 
Descr varchar(500),
Waybill varchar(50),
Other1 int, 
Other2 int,
Other3 int,
other4 varchar(50),
other5 varchar(50),
other6 varchar(50)
)

DECLARE @TempDetail as Table
(
LineID bigint, 
DocID bigint, 
StockID bigint, 
StockCode varchar(4000), 
StockDescription varchar(8000), 
Qty float, 
SplitQty float, 
SplitLength float, 
SplitWidth float, 
SplitHeight float, 
PriceCategoryID int, 
CostPRiceEx float, 
PRiceEx float,
DiscPerc float,
TaxTypeID int, 
Tax float, 
IsMarginBased bit, 
MarkupPerc float, 
WastePerc float, 
Comments varchar(4000), 
ContainerID int, 
GroupName varchar(4000), 
ComponentOfLineID bigint, 
Rank int, 
SupplierID int, 
ClientID int, 
ProjectID int, 
DivisionID int, 
REportCategoryID int, 
SerialNumber varchar(1000),  
useLandedCost bit, 
ETADate datetime, 
AssetID int, 
StockBatchID bigint,
HandlingFeePerc float, 
JobDepartmentID int, 
WaybillNum  varchar(1000)
)

DECLARE @IDs as Table
(
DocID bigint
)
DECLARE @LineIDs as Table
(
NewDocID bigint,
NewLineID bigint,
OldLineID bigint
)

DECLARE @NewDocID bigint
DECLARE @NewDocNp bigint

/*******************************************************************************************************
Get the master and detail records
*******************************************************************************************************/
INSERT INTO @TempMaster (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, PreviousDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax, DocNo, RuleID, AttentionOf,DeliveryAddressID, Descr,Waybill,
Other1, Other2,Other3,other4,other5,other6)

	--Debtors
	SELECT Top 1 CreatedBy, getdate() as [DateCreated], getdate() as [DateCompleted], EntityID as [ClientID], @DocTypeToCreate as [DocType], DocStatus, Memo, PreviousDocID, SalesRepID, ClientPo, getdate() as  [LastUpdated], ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax, null as [DocNo], RuleID, AttentionOf,DeliveryAddressID, Descr,Waybill,
	Other1, Other2,Other3,other4,other5,other6
	FROM DEBTOR_MASTER WHERE DocID = @FromDocID AND DocType = @FromDocType
	UNION ALL
	--Creditors
	SELECT Top 1 CreatedBy, getdate() as [DateCreated], getdate() as [DateCompleted], null as [ClientID], @DocTypeToCreate as [DocType], DocStatus, Memo, PreviousDocID, SalesRepID, ClientPo, getdate() as  [LastUpdated], ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax, null as [DocNo], RuleID, AttentionOf, null as [DeliveryAddressID], Descr, null as [Waybill],
	null as [Other1], null as [Other2], null as [Other3], null as [other4], null as [other5], null as [other6]
	FROM CREDITOR_MASTER WHERE DocID = @FromDocID AND DocType = @FromDocType
	UNION ALL
	--Jobs
	SELECT Top 1 CreatedBy, getdate() as [DateCreated], getdate() as [DateCompleted], EntityID as [ClientID], @DocTypeToCreate as [DocType], PS.ProjectState , ProjectNotes , FromDocID , SalesRepID, ClientPo, getdate(), ProjectID, null as [ETA], DivID,   
	null as [Delivery], null as [Courier] , null as [Address], null as [City], null as [Region],  null as [Country], null as [Code], Currency, Roe, TaxTypeID, Tax, null as [DocNo], null as [RuleID], null as [AttentionOf], null as [DeliveryAddressID], ProjectNum as [Descr], null as [Waybill],
	null as [Other1], null as [Other2], null as [Other3], null as [other4], null as [other5], null as [other6]
	FROM Projects P
	LEFT JOIN (SELECT * FROM ProjectState ) PS
	ON P.ProjectStateID = PS.ProjectStateID 
	WHERE ProjectID = @FromDocID AND 'Job' = @FromDocType
	UNION ALL
	--Quotes
	SELECT Top 1 CreatedBy, getdate() as [DateCreated], getdate() as [DateCompleted], EntityID as [ClientID], @DocTypeToCreate as [DocType], DocStatus , Memo, PreviousDocID, SalesRepID, ClientPo, getdate() as  [LastUpdated], ProjectID, ISNULL(ETA,DeliveryDate), DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax, null as [DocNo], null as [RuleID], AttentionOf, null as [DeliveryAddressID], Descr, null as [Waybill],
	accCostOther1 , accCostOther2,accCostOther3,accCostOther4,accCostOther5,accCostOther6
	FROM COST_ESTIMATE_MASTER WHERE DocID = @FromDocID AND ('Quote' = @FromDocType OR 'Cost Estimate' = @FromDocType )   
	UNION ALL
	--Expenditures
	SELECT Top 1 CreatedBy, getdate() as [DateCreated], getdate() as [DateCompleted], ClientID as [ClientID], @DocTypeToCreate as [DocType], DocStatus , Memo, PreviousDocID, CreatedBy, ClientPo, getdate() as  [LastUpdated], ProjectID, null as [ETA], DivisionID,   
	null as [Delivery], null as [Courier] , null as [Address], null as [City], null as [Region], null as [Country],  null as [Code], Currency, Roe, TaxTypeID, Tax, null as [DocNo], null as [RuleID], null as [AttentionOf], null as [DeliveryAddressID], null as [Descr], null as [Waybill],
	null as [Other1], null as [Other2], null as [Other3], null as [other4], null as [other5], null as [other6]
	FROM EXPENDITURE_MASTER WHERE DocID = @FromDocID AND DocType = @FromDocType


INSERT INTO @TempDetail (LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
HandlingFeePerc, JobDepartmentID, WaybillNum)
	--Debtor Lines
	SELECT DD.LineID, DD.DocID, DD.StockID, StockCode, StockDescription, Qty  - isnull(DDProcessed.QtyDispatched,0) - isnull(JS.JobDispatched,0)  as [Qty], SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, DD.PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, DD.ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, DD.ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT DocID, PreviousDocID, ProjectID FROM DEBTOR_MASTER ) DM
	ON DD.DocID = DM.DocID
	LEFT JOIN (SELECT sum(DD.Qty) as [QtyDispatched], DM.PreviousDocid, DD.StockID, DD.ContainerID, isnull(DD.PriceEx,0) as [PriceEx]
			   FROM DEBTOR_MASTER DM
			   LEFT JOIN DEBTOR_DETAIL DD
				ON DM.DocID = DD.DocID
				WHERE DM.Doctype = 'Dispatch Note'
				AND @FromDocType = 'Sales Order'
				AND @AdjustQtyFromPreviousDoc =1
				GROUP BY  DM.PreviousDocid, DD.StockID, DD.ContainerID, DD.PriceEx
				) DDProcessed
		ON DM.DocID = DDProcessed.PreviousDocid AND DD.StockID = DDProcessed.StockID AND DD.ContainerID = DDProcessed.ContainerID AND isnull(DD.PriceEx,0) = isnull(DDProcessed.PriceEx,0) 
	LEFT JOIN (SELECT ProjectID, StockID, SUM(Qty) AS [JobDispatched] FROM Job_Stock WHERE  @FromDocType = 'Sales Order' AND @AdjustQtyFromPreviousDoc =1 GROUP BY ProjectID, StockID) JS
		ON JS.ProjectID = isnull(DD.Projectid,DM.ProjectID) AND JS.StockID = DD.StockID	
	WHERE DD.DocID = @FromDocID AND @FromDocType in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note')
	AND ((@ExcludeComponents =1 AND isnull(ComponentOfLineID,0 ) = 0 ) OR  @ExcludeComponents = 0)
	AND ((@ExcludeMainItems =1 AND isnull(ComponentOfLineID,0 ) <> 0 ) OR  @ExcludeMainItems = 0)	
	UNION ALL
	--Creditor Lines
	SELECT LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, null as [IsMarginBased], MarkupPerc, null AS [WastePerc], Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, NULL AS [SupplierID], ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM CREDITOR_DETAIL 
	WHERE DocID = @FromDocID AND @FromDocType in ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Supplier Dispatch Note')
	UNION ALL
	--Job Lines
	SELECT LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, null as [ETADate], AssetID, StockBatchID,
	null as [HandlingFeePerc], JobDepartmentID, WaybillNum 
	FROM Job_Stock
	WHERE DocID = @FromDocID AND @FromDocType in ('Job')
	AND ((@ExcludeComponents =1 AND isnull(ComponentOfLineID,0 ) = 0 ) OR  @ExcludeComponents = 0)
	AND ((@ExcludeMainItems =1 AND isnull(ComponentOfLineID,0 ) <> 0 ) OR  @ExcludeMainItems = 0)
	UNION ALL
	--Quote Lines
	SELECT LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, null as [SerialNumber],  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, null as [WaybillNum ]
	FROM COST_ESTIMATE_DETAIL 
	WHERE DocID = @FromDocID AND @FromDocType in ('Quote', 'Cost Esitmate')
	AND ((@ExcludeComponents =1 AND isnull(ComponentOfLineID,0 ) = 0 ) OR  @ExcludeComponents = 0)
	AND ((@ExcludeMainItems =1 AND isnull(ComponentOfLineID,0 ) <> 0 ) OR  @ExcludeMainItems = 0)
	UNION ALL
	--Expenditure Lines
	SELECT DocID as [LineID], DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx, null as [DiscPerc],TaxTypeID, Tax, null as [IsMarginBased], null as [MarkupPerc], null as [WastePerc], Comments, FromContainerID, null as [GroupName], null as [ComponentOfLineID], 
	1 as [Rank], SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  null as [useLandedCost], null as[ETADate], AssetID, StockBatchID,
	null as [HandlingFeePerc], JobDepartmentID, null as [WaybillNum]
	FROM EXPENDITURE_MASTER  
	WHERE DocID = @FromDocID AND @FromDocType in ('Stock Transfer', 'Stock Disbursement', 'Purchase', 'Expense Claim', 'Requisition')


/*******************************************************************************************************
Get the previous documents' line items for quantity adjustments
*******************************************************************************************************/
/*
IF  @AdjustQtyFromPreviousDoc  = 1 
BEGIN
	INSERT INTO @TempDetail (LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum)
	--Debtor Lines
	SELECT LineID, DD.DocID, StockID, StockCode, StockDescription, -Qty, -SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT DocID, PreviousDocID, DocType FROM DEBTOR_MASTER) DM
	ON DD.DocID = DM.DocID 
	LEFT JOIN (SELECT DocType, PreviousDocID FROM @TempMaster WHERE isnull(PreviousDocID,0) <> 0)   TM
 	ON DM.PreviousDocID = TM.PreviousDocID  AND DM.DocType = @FromDocType 
	WHERE TM.PreviousDocID Is not Null
	AND ((@ExcludeComponents =1 AND isnull(ComponentOfLineID,0 ) = 0 ) OR  @ExcludeComponents = 0)
	AND ((@ExcludeMainItems =1 AND isnull(ComponentOfLineID,0 ) <> 0 ) OR  @ExcludeMainItems = 0)
	UNION ALL
	--Creditor Lines
	SELECT LineID,DD.DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, null as [IsMarginBased], MarkupPerc, null AS [WastePerc], Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, NULL AS [SupplierID], ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM CREDITOR_DETAIL DD
	LEFT JOIN (SELECT DocID, PreviousDocID, DocType FROM DEBTOR_MASTER) DM
	ON DD.DocID = DM.DocID 
	LEFT JOIN (SELECT DocType, PreviousDocID FROM @TempMaster WHERE isnull(PreviousDocID,0) <> 0)   TM
 	ON DM.PreviousDocID = TM.PreviousDocID  AND DM.DocType = @FromDocType 
	WHERE TM.PreviousDocID Is not Null	
END
*/

/*******************************************************************************************************
Get the previous documents' intangible line items if this is being creatred from a stock-only document
*******************************************************************************************************/
IF @FromDocType = 'Dispatch Note' 
BEGIN
	INSERT INTO @TempDetail (LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum)
	--Debtor Lines
	SELECT LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM DEBTOR_DETAIL 
	WHERE DocID = (SELECT isnull(PreviousDocID,0) FROM @TempMaster ) 
	AND ((@ExcludeComponents =1 AND isnull(ComponentOfLineID,0 ) = 0 ) OR  @ExcludeComponents = 0)
	AND ((@ExcludeMainItems =1 AND isnull(ComponentOfLineID,0 ) <> 0 ) OR  @ExcludeMainItems = 0)
	AND isnull(StockID,0) Not IN (SELECT StockID FROM AccStock where IsTangible = 1)
END
IF @FromDocType = 'Goods Received Note' 
BEGIN
	INSERT INTO @TempDetail (LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum)

	--Creditor Lines
	SELECT LineID, DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, null as [IsMarginBased], MarkupPerc, null AS [WastePerc], Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, NULL AS [SupplierID], ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum 
	FROM CREDITOR_DETAIL 
	WHERE DocID = (SELECT isnull(PreviousDocID,0) FROM @TempMaster ) 
	AND  isnull(StockID,0) Not IN (SELECT StockID FROM AccStock where IsTangible = 1)
END

/*******************************************************************************************************
Create the new document
*******************************************************************************************************/

--Debtors
IF @DocTypeToCreate in  ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note')
BEGIN
	INSERT INTO DEBTOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, PreviousDocID,CEDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,  RuleID, AttentionOf,DeliveryAddressID, Descr,Waybill,Other1, Other2,Other3,other4,other5,other6)
	OUTPUT INSERTED.DocID INTO  @IDs 
	SELECT CreatedBy, DateCreated, DateCompleted, EntityID, DocType, @SetDocStatus as  [DocStatus], Memo, PreviousDocID,@FromDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,  RuleID, AttentionOf,DeliveryAddressID, Descr,Waybill,Other1, Other2,Other3,other4,other5,other6 
	FROM @TempMaster 

	INSERT INTO DEBTOR_DETAIL ( DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum, Timesheetid  )
	OUTPUT INSERTED.DocID ,INSERTED.LineID, INSERTED.Timesheetid INTO @LineIDs(NewDocID, NewLineID,OldLineID )
	SELECT M.DocID, D.StockID, StockCode, StockDescription, sum(isnull(Qty,0)), sum(isnull(SplitQty,0)), SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, max(ComponentOfLineID), 
	Max(Rank), SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum, max(LineID) as [TempLineID]
	FROM @TempDetail D
	CROSS JOIN (SELECT DocID  FROM @IDs ) M
	LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
	ON D.StockID = STK.StockID
	WHERE ((@DocTypeToCreate = 'Dispatch Note' AND STK.IsTangible = 1)  OR @DocTypeToCreate <> 'Dispatch Note')
	GROUP BY M.DocID, D.StockID, StockCode, StockDescription, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, ContainerID, GroupName,
	SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum ,Comments
	HAVING  (sum(isnull(Qty,0)) <> 0 OR isnull(D.StockID,0) <> 0 )

	UPDATE DEBTOR_DETAIL
	SET ComponentOfLineID = L.NewLineID ,
	Timesheetid = null
	FROM DEBTOR_DETAIL DD
	LEFT JOIN @LineIDs L
	ON DD.ComponentOfLineID = L.OldLineID 
	WHERE L.NewLineID is not null


END

--Creditors
IF @DocTypeToCreate in  ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Supplier Dispatch Note')
BEGIN
	INSERT INTO CREDITOR_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID, DocType,  DocStatus , Memo, PreviousDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,  RuleID, AttentionOf, Descr)
	OUTPUT INSERTED.DocID INTO  @IDs 
	SELECT CreatedBy, DateCreated, DateCompleted, EntityID, DocType, @SetDocStatus, Memo,isnull( PreviousDocID, @FromDocID ), SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,  RuleID, AttentionOf, Descr
	FROM @TempMaster 

	INSERT INTO CREDITOR_DETAIL ( DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax,  MarkupPerc,  Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank,  ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum )
	SELECT M.DocID, D.StockID, StockCode, StockDescription, sum(isnull(Qty,0)), sum(isnull(SplitQty,0)), SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, CostPRiceEx,DiscPerc,TaxTypeID, Tax,  MarkupPerc,  Comments, ContainerID, GroupName, max(ComponentOfLineID), 
	Max(Rank),  ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum
	FROM @TempDetail D
	CROSS JOIN (SELECT DocID  FROM @IDs ) M
	LEFT JOIN (SELECT StockID, IsTangible FROM AccStock) STK
	ON D.StockID = STK.StockID
	WHERE ((@DocTypeToCreate = 'Goods Received Note' AND STK.IsTangible = 1)  OR @DocTypeToCreate <> 'Goods Received Note')
	GROUP BY M.DocID, D.StockID, StockCode, StockDescription, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, ContainerID, GroupName,
	SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID, SerialNumber,  useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, WaybillNum ,Comments
	HAVING  (sum(isnull(Qty,0)) <> 0 OR isnull(D.StockID,0) <> 0 )
END
--Quotes
IF @DocTypeToCreate in  ('Quote','Cost Estimate')
BEGIN
	INSERT INTO COST_ESTIMATE_MASTER (CreatedBy, DateCreated, DateCompleted, EntityID,  DocStatus, Memo, PreviousDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,   AttentionOf, Descr,  accCostOther1, accCostOther2,accCostOther3,accCostother4,accCostother5,accCostother6)
	OUTPUT INSERTED.DocID INTO  @IDs 
	SELECT CreatedBy, DateCreated, DateCompleted, EntityID,  @SetDocStatus, Memo, PreviousDocID, SalesRepID, ClientPo, LastUpdated, ProjectID, ETA, DivisionID,   
	Delivery, Courier , Address, City, Region, Country, Code, Currency, Roe, TaxTypeID, Tax,   AttentionOf, Descr,Other1, Other2,Other3,other4,other5,other6 
	FROM @TempMaster 

	INSERT INTO COST_ESTIMATE_DETAIL ( DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID,   useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, ShippingDocID  )
	OUTPUT INSERTED.DocID ,INSERTED.LineID, INSERTED.ShippingDocID  INTO @LineIDs(NewDocID, NewLineID,OldLineID )
	SELECT M.DocID, StockID, StockCode, StockDescription, sum(isnull(Qty,0)), sum(isnull(SplitQty,0)), SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, max(ComponentOfLineID), 
	Max(Rank), SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID,   useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID,  max(LineID) as [TempLineID]
	FROM @TempDetail D
	CROSS JOIN (SELECT DocID  FROM @IDs ) M
	GROUP BY M.DocID, StockID, StockCode, StockDescription, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, ContainerID, GroupName,
	SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID,   useLandedCost, ETADate, AssetID, StockBatchID,
	HandlingFeePerc, JobDepartmentID, Comments
	HAVING  (sum(isnull(Qty,0)) <> 0 OR isnull(D.StockID,0) <> 0 )

	UPDATE COST_ESTIMATE_DETAIL
	SET ComponentOfLineID = L.NewLineID ,
	ShippingDocID = null
	FROM COST_ESTIMATE_DETAIL DD
	LEFT JOIN @LineIDs L
	ON DD.ComponentOfLineID = L.OldLineID 
	WHERE L.NewLineID is not null
END
--Jobs
IF @DocTypeToCreate in  ('Job')
BEGIN
	INSERT INTO Projects (CreatedBy, DateAdded, DateCompleted, EntityID, IsJob,  ProjectNotes , FromDocID, SalesRepID, ClientPo, DateModified,  DivID,   
	Currency, Roe, TaxTypeID, Tax, ProjectName, ProjectStateID  )
	OUTPUT INSERTED.ProjectID  INTO  @IDs 
	SELECT CreatedBy, DateCreated, DateCompleted, EntityID,  1, Memo, isnull(PreviousDocID, @FromDocID ), SalesRepID, ClientPo, LastUpdated,  DivisionID,   
	Currency, Roe, TaxTypeID, Tax,Descr, PS.ProjectStateID 
	FROM @TempMaster TM
	LEFT JOIN (SELECT top 1 * FROM ProjectState where ProjectState like @SetDocStatus) PS
	ON isnull(@SetDocStatus,'') <> ''

	INSERT INTO Job_Stock ( DocID, StockID, StockCode, StockDescription, Qty, SplitQty, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, 
	Rank, SupplierID, ClientID, ProjectID, DivisionID, REportCategoryID,   useLandedCost,  AssetID, StockBatchID,
	 JobDepartmentID, ShippingDocID  )
	OUTPUT INSERTED.ProjectID ,INSERTED.LineID, INSERTED.ShippingDocID  INTO @LineIDs(NewDocID, NewLineID,OldLineID )
	SELECT M.DocID, StockID, StockCode, StockDescription, sum(isnull(Qty,0)), sum(isnull(SplitQty,0)), SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, max(ComponentOfLineID), 
	Max(Rank), SupplierID, ClientID,  M.DocID as [ProjectID], DivisionID, REportCategoryID,   useLandedCost,  AssetID, StockBatchID,
	JobDepartmentID,  max(LineID) as [TempLineID]
	FROM @TempDetail D
	CROSS JOIN (SELECT DocID  FROM @IDs ) M
	GROUP BY M.DocID, StockID, StockCode, StockDescription, SplitLength, SplitWidth, SplitHeight, PriceCategoryID, 
	CostPRiceEx, PRiceEx,DiscPerc,TaxTypeID, Tax, IsMarginBased, MarkupPerc, WastePerc, ContainerID, GroupName,
	SupplierID, ClientID, DivisionID, REportCategoryID,   useLandedCost,  AssetID, StockBatchID,
	JobDepartmentID, Comments
	HAVING  (sum(isnull(Qty,0)) <> 0 OR isnull(D.StockID,0) <> 0 )
	
	UPDATE Job_Stock
	SET ComponentOfLineID = L.NewLineID ,
	ShippingDocID = null
	FROM Job_Stock DD
	LEFT JOIN @LineIDs L
	ON DD.ComponentOfLineID = L.OldLineID 
	WHERE L.NewLineID is not null
END
--Expenditures
/*IF @DocTypeToCreate in ('Stock Transfer', 'Stock Disbursement', 'Purchase', 'Expense Claim', 'Requisition')
BEGIN
	INSERT INTO EXPENDITURE_MASTER (CreatedBy, DateCreated, DateCompleted, ClientID, DocType, DocStatus, Memo, PreviousDocID , ClientPo, LastUpdated, ProjectID,  DivisionID,   
	 Currency, Roe, TaxTypeID, Tax)
	OUTPUT INSERTED.DocID INTO  @IDs 
	SELECT CreatedBy, DateCreated, DateCompleted, EntityID, DocType, @SetDocStatus as  [DocStatus], Memo, isnull(PreviousDocID, @FromDocID ), ClientPo, LastUpdated, ProjectID, DivisionID,   
	Currency, Roe, TaxTypeID, Tax 
	FROM @TempMaster 
END*/


SET @NewDocID =  (SELECT Top 1 DocID FROM @IDs )

/*******************************************************************************************************
Perform any stock movements
*******************************************************************************************************/
IF @DocTypeToCreate in  ('Dispatch Note') AND @SetDocStatus = 'Completed' AND @AutoAllocateSN = 1
BEGIN
	--Auto-allocate serial numbers
	DECLARE @ID as bigint = 0
	DECLARE @Top as int = 0
	DECLARE @TempSN as table
	(
	ID int identity (1,1),
	StockID Bigint,
	DocID Bigint,
	DocType Varchar(400),
	LineID Bigint, 
	ContainerID bigint,
	DateCompleted datetime,
	QtyToScan Float,
	ReportCategoryID int,
	ProjectID int,
	JobDepartmentID int
	)
	
	INSERT INTO @TempSN (StockID, DocID, DocType, LineID, ContainerID, DateCompleted,  QtyToScan, ReportCategoryID, ProjectID,JobDepartmentID  )		
	SELECT  
	DD.StockID, DD.DocID, DM.DocType, DD.LineID, DD.ContainerID, DM.DateCompleted,  sum(isnull(DD.Qty,0)) - isnull(SC.QtyAlreadyScanned,0) as [QtyToScan],
	DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID ), DD.JobDepartmentID 
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT * FROM DEBTOR_MASTER ) DM
		ON DD.DocID = DM.DocID 
	LEFT JOIN (SELECT * FROM AccStock) STK
		ON DD.StockID = STK.StockID
	LEFT JOIN (SELECT Sum(-qty) as [QtyAlreadyScanned], LineID, DocType, DocID FROM AccStockControl Group By LineID, DocType, DocID) SC
		ON SC.DocType = DM.DocType AND SC.LineID = DD.LineID AND SC.DocID = DD.DocID
	WHERE 
	STK.IsTangible = 1 
	AND STK.RequiresScanning = 1
	AND DD.Qty > 0
	AND DD.DocID = @NewDocID
	GROUP BY DD.StockID, DD.DocID, DM.DocType, DD.LineID,DD.ContainerID , DM.DateCompleted, SC.QtyAlreadyScanned,DD.ReportCategoryID, isnull(DD.ProjectID, DM.ProjectID ), DD.JobDepartmentID 

	SET @ID = (SELECT Min(ID) FROM @TempSN WHERE ID > isnull(@ID,0))
	WHILE isnull(@ID,0) > 0 
	BEGIN 
		SET @Top = (SELECT Top 1 round(QtytoScan,0)  FROM @TempSN WHERE ID = @ID)

		INSERT INTO AccStockControl  (StockID, DocID, DocType, LineID, AdjustDate, Qty, PurchasedBy, SoldBy, Ratio, SerialNumber, DivisionID, ContainerID, ReportCategoryID, ProjectID, JobDepartmentID)
		SELECT Top  (@Top) TSN.StockID, TSN.DocID, TSN.DocType, TSN.LineID , TSN.DateCompleted, -1 / SC.Ratio  as [Qty], SC.PurchasedBy, SC.SoldBy, SC.Ratio , SC.SerialNumber, SC.DivisionID, TSN.ContainerID, TSN.ReportCategoryID, TSN.ProjectID, TSN.JobDepartmentID
		FROM @TempSN TSN
		LEFT JOIN (SELECT * FROM AccStockControl) SC
		ON TSN.StockID = SC.StockID AND TSN.ContainerID = SC.ContainerID 
		WHERE SC.StockControlID is not null
		AND TSN.ID = @ID
		GROUP BY TSN.StockID, TSN.DocID, TSN.LineID, TSN.DocType, TSN.DateCompleted, TSN.ContainerID, SC.PurchasedBy, SC.SoldBy, SC.Ratio, SC.SerialNumber, SC.StockBatchID, SC.DivisionID,TSN.ReportCategoryID, TSN.ProjectID, TSN.JobDepartmentID 
		HAVING Sum(SC.Qty * SC.Ratio) > 0

		SET @ID = (SELECT Min(ID) FROM @TempSN WHERE ID > isnull(@ID,0))
	END	
END

IF @DocTypeToCreate in  ('Dispatch Note') AND @SetDocStatus = 'Completed' 
BEGIN
	INSERT INTO @Errors (  Error )
	EXEC SP_StockDispatch @NewDocID
	IF (SELECT Count(Error) FROM @Errors WHERE replace(isnull(Error,''),char(13),'') <> '' AND ISNUMERIC(Error) = 0) > 0 
	BEGIN
		SELECT Error as [Result] FROM @Errors 
		UPDATE DEBTOR_MASTER SET DocStatus = 'Open' WHERE DocID = @NewDocID 
	END
END

IF @DocTypeToCreate in  ('Goods Received Note') AND @SetDocStatus = 'Completed' 
BEGIN
	--INSERT INTO @Errors 
	--EXEC SP_StockReceipt @NewDocID  
	IF (SELECT Count(Error) FROM @Errors WHERE Error <> '') > 0 
	BEGIN
		UPDATE CREDITOR_MASTER SET DocStatus = 'Open' WHERE DocID = @NewDocID 
	END
END

/*******************************************************************************************************
Return the new DocID
*******************************************************************************************************/
EXEC SP_SetDocNo @NewDocID, @DocTypeToCreate 


IF (SELECT Count(Error) FROM @Errors WHERE Error <>'' and ISNUMERIC(Error) = 0) = 0 
BEGIN
	SELECT @NewDocID as [Result]
END 

SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO