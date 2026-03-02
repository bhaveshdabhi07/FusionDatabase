SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_StockReceiving] 
(
@UserID int,
@DisplaySummary bit = 0, 
@FilterDocID bigint = 0,
@FilterSupplierID int =0 , 
@FilterSupplierAccountNumber varchar(4000) ='', 
@FilterSupplierName varchar (4000) ='', 
@FilterDocumentNumber bigint =0, 
@FilterContainerID int = 0, 
@FilterContainer varchar(1000) = '',
@FilterDeliveryFromDate datetime=null, 
@FilterDeliveryToDate datetime=null
)

AS


--Created by		:	Hal Fynn
--Created date		:	2017/09/12 16:47
--Last modified by	:	Freddy Schlechter
--Last modified	:	2020/06/18 13:24 

/*
DECLARE @UserID int = 1
DECLARE @DisplaySummary bit = 0
DECLARE @FilterDocID bigint = 0
DECLARE @FilterSupplierID int =0  
DECLARE @FilterSupplierAccountNumber varchar(4000) =''
DECLARE @FilterSupplierName varchar (4000) =''
DECLARE @FilterDocumentNumber bigint =0
DECLARE @FilterContainerID int = 0
DECLARE @FilterContainer varchar(1000) = ''
*/


SET ANSI_WARNINGS OFF
SET NOCOUNT ON


/*************************************************************************************
SUMMARY REPORT
**************************************************************************************/
 
IF @DisplaySummary = 1 
BEGIN
		--STEP 1-A: Create the Summary report
		SELECT 
		CONVERT(BIGINT,MAX(A.DocID)) as [DocID],
		CONVERT(VARCHAR,'Purchase Order') as [DocType],
		CONVERT(INT,MAX(A.DocNo)) AS [DocNo], 
		CONVERT(VARCHAR,A.DocStatus) as [Status],
		CONVERT(VARCHAR,A.ClientPO) as [SupplierOrder],
		CONVERT(VARCHAR,A.Descr) as [OrderDescription],
		CONVERT(VARCHAR,A.Memo) as [Notes],
		CONVERT(VARCHAR,CASE WHEN isnull(A.Delivery,0) = 1 THEN 'Delivery' ELSE 'Collection' END) as [CollectDeliver],
		CONVERT(VARCHAR,A.Accountnum) as [SupplierAcc],
		CONVERT(VARCHAR,A.Company) AS [Supplier],
		CONVERT(VARCHAR,'') as [CollectionAddress],
		CONVERT(VARCHAR, MAX(A.DeliveryDate), 111) AS [DeliveryDate],
		CONVERT(VARCHAR,A.[ProcurementRep]) as [ProcurementRep],
		A.[ProcurementRepPic] as ProcurementRepPic,
		CONVERT(VARCHAR,A.DateCreated,111) as [DateCreated],
		CONVERT(VARCHAR,A.DueDate,111) as [DueDate],
		CONVERT(VARCHAR,[ShipContainer]) as ShipContainer,
		CONVERT(VARCHAR,[ShipIndentNo]) as ShipIndentNo,
		CONVERT(VARCHAR,[SealNo]) as SealNo,
		CONVERT(VARCHAR,[A].[IntoContainer]) as IntoContainer,
		Cast(SUM([A].[Qty Expected]) as decimal(18,4))  AS [QtyOnPO],
		Cast(SUM([A].[Received]) as decimal(18,4))  AS [QtyReceived],
		Cast(SUM([A].[Qty Expected]) - SUM([A].[Received]) as decimal(18,4)) AS [Variance],
		Cast(COUNT([A].StockID) as int) as [ItemCount],
		ISNULL(A.RequiresBatchNo,0) as RequiresBatchNo,
		ISNULL(A.RequiresScanning,0) as RequiresScanning,
		A.DivisionID
		FROM 
			(
			SELECT 
				DD.LineID,
				DD.DocID,
				DD.Stockid,
				DM.DocStatus,
				DM.ClientPO,
				DM.DateCreated,
				DM.DueDate,
				DM.Descr,
				DM.Memo,
				SR.[ProcurementRep],
				SR.ProcurementRepPic,
				DD.StockCode,
				SHPC.ContainerNo as [ShipContainer],
				SHPC.IndentNumber as [ShipIndentNo],
				SHPC.SealNumber as [SealNo],
				DD.StockDescription,
				DD.Comments,
				E.EntityID,
				E.Company,
				E.Accountnum,
				DM.DocNo, 
				DM.DateCompleted, 
				DM.DeliveryDate,
				DM.Delivery,
				LP.Value AS [Unit],
				DD.Qty AS [Qty Expected],
				sum(ISNULL(CD.Qty,0))  AS [Received],
				ISNULL(DD.DivisionID, DM.DivisionID) AS [DivisionID],
				LL.Value AS [IntoContainer],
				DD.ContainerID,
				DM.ClientPO  AS [Ref], 
				DM.DocType,
				DM.PreviousDocID,
				STK.Barcode,
				STK.RequiresBatchNo,
				STK.RequiresScanning
			FROM CREDITOR_DETAIL DD
			LEFT JOIN (SELECT DocID, DocType, DocNo, EntityID, DateCompleted, DeliveryDate, DateCreated, DueDate , DivisionID, PreviousDocID, ClientPO, DocStatus, Descr ,Memo, Delivery, SalesRepID  FROM CREDITOR_MASTER ) DM
				ON DD.DocID = DM.DocID
			LEFT JOIN (SELECT DocID, DocNo, DocType, ClientPO, PreviousDocID FROM CREDITOR_MASTER WHERE DocType = ('Goods Received Note')) CM 
				ON DM.PreviousDocID = CM.DocID OR CM.PreviousDocID = DM.DocID OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID) OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID))
			LEFT JOIN (SELECT  DocID, StockID, sum(Qty) as [Qty] FROM CREDITOR_DETAIL GROUP BY DocID, StockID) CD
				ON CM.DocID = CD.DocID AND  DD.StockID = CD.StockID
			LEFT JOIN (SELECT StockID, IsTangible, PurchasedBy, Barcode,RequiresBatchNo,RequiresScanning FROM AccStock) STK
				ON DD.StockID = STK.StockID 
			LEFT JOIN Lookup LP
				ON STK.PurchasedBy = LP.LookupID 
			LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E
				ON DM.EntityID = E.EntityID
			LEFT JOIN LinkLookup LL 
				ON DD.ContainerID = LL.LinkLookupID 
			LEFT JOIN (SELECT * FROM SHIPPING_CONTAINER ) SHPC
				ON DD.ShippingDocID = ShPC.ShippingContainerID 
			LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [ProcurementRep],StaffPicture as ProcurementRepPic FROM Staff ) SR
				ON DM.SalesRepID = SR.StaffID 
			WHERE DM.DocType = ('Purchase Order')
			AND STK.IsTangible = 1 
			AND DM.DocStatus <> 'Open'
			/********FILTERING****************/
			AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID) 
			AND (isnull(@FilterDocID,0) = 0 OR DM.DocID = @FilterDocID)
			AND (isnull(@FilterSupplierID,0) = 0 OR E.EntityID = @FilterSupplierID)
			AND (isnull(@FilterSupplierAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterSupplierAccountNumber + '%' )
			AND (isnull(@FilterSupplierName,'') = '' OR E.Company  like '%' + @FilterSupplierName + '%' OR DM.ClientPO LIKE '%' + @FilterSupplierName +'%')
			AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DM.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR DM.ClientPO LIKE '%' + Convert(varchar,@FilterDocumentNumber) + '%')
			AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
			AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterContainer  + '%')
			AND (@FilterDeliveryFromDate is null OR DM.DeliveryDate>=@FilterDeliveryFromDate)
			AND (@FilterDeliveryToDate is null OR DM.DeliveryDate<=@FilterDeliveryToDate)
			/********FILTERING****************/
			GROUP BY 
			DD.LineID,
				DD.DocID,
				DD.Stockid,
				DM.DocStatus,
				DM.ClientPO,
				DM.DateCreated,
				DM.DueDate,
				DM.Descr,
				DM.Memo,
				SR.[ProcurementRep],
				SR.ProcurementRepPic,
				DD.StockCode,
				SHPC.ContainerNo,
				SHPC.IndentNumber,
				SHPC.SealNumber ,
				DD.StockDescription,
				DD.Comments,
				E.EntityID,
				E.Company,
				E.Accountnum,
				DM.DocNo, 
				DM.DateCompleted, 
				DM.DeliveryDate,
				DM.Delivery,
				LP.Value,
				DD.Qty,
				ISNULL(DD.DivisionID, DM.DivisionID),
				LL.Value,
				DD.ContainerID,
				DM.ClientPO ,
				DM.DocType,
				DM.PreviousDocID,
				STK.Barcode,
				STK.RequiresBatchNo,
				STK.RequiresScanning
				
			) A
	GROUP BY A.Company,  A.[IntoContainer],[ShipContainer],[ShipIndentNo],	[SealNo], A.DocStatus, A.ClientPO, A.Descr, A.Memo, A.Accountnum, A.Delivery,
	A.DateCreated, A.DueDate, A.[ProcurementRep], A.[ProcurementRepPic],A.RequiresBatchNo,
				A.RequiresScanning, A.DivisionID
	HAVING ROUND(SUM([A].[Qty Expected]), 2) - ROUND(SUM([A].[Received]), 2) > 0
	Order By DocID

END


/*************************************************************************************
DETAILED REPORT
**************************************************************************************/

IF @DisplaySummary = 0
BEGIN
		--STEP 1-B: Create the detailed report
		SELECT 
		CONVERT(BIGINT,max(A.LineID)) as [LineID], 
		CONVERT(BIGINT,A.DocID) as [DocID],
		CONVERT(VARCHAR,'Purchase Order') as [DocType],
		CONVERT(int,A.DocNo) as DocNo,
		CONVERT(VARCHAR,A.DocStatus) as [Status],
		CONVERT(VARCHAR,A.ClientPO) as [SupplierOrder],
		CONVERT(VARCHAR,CASE WHEN isnull(A.Delivery,0) = 1 THEN 'Delivery' ELSE 'Collection' END) as [CollectDeliver],
		CONVERT(VARCHAR,A.Accountnum) as [SupplierAcc],
		CONVERT(VARCHAR,A.Company) AS [Supplier],
		CONVERT(VARCHAR,'') as [CollectionAddress],
		CONVERT(VARCHAR, MAX(A.DeliveryDate), 111) AS [DeliveryDate],
		CONVERT(VARCHAR, A.[ProcurementRep]) as [ProcurementRep],
		A.[ProcurementRepPic] as ProcurementRepPic,
		CONVERT(VARCHAR, A.DueDate) as [DueDate],
		CONVERT(bigint,A.StockID) as [StockID],
		CONVERT(VARCHAR,  A.StockCode ) as [Code],
		CONVERT(VARCHAR,A.StockDescription) as [Description],
		CONVERT(VARCHAR,A.Comments) as [Comments],
		CONVERT(int,A.ContainerID) as ContainerID,
		CONVERT(VARCHAR,A.IntoContainer) as [Container],
		CONVERT(VARCHAR,A.Bin) as Bin,
		Cast(SUM([A].[Qty Expected]) as decimal(18,4))  AS [QtyOnPO],
		Cast(SUM([A].[Received]) as decimal(18,4))  AS [QtyReceived],
		Cast(SUM([A].[Qty Expected]) - SUM([A].[Received]) as decimal(18,4)) AS [Variance],
		1 as [ItemCount],
		ISNULL(A.RequiresBatchNo,0) as RequiresBatchNo,
		ISNULL(A.RequiresScanning,0) as RequiresScanning,
		A.DivisionID
		FROM 
			(
			SELECT 
				DD.LineID,
				DD.DocID,
				DD.Stockid,
				DM.DocStatus,
				DM.ClientPO,
				DM.DateCreated,
				DM.DueDate,
				DM.Descr,
				DM.Memo,
				SR.[ProcurementRep],
				SR.[ProcurementRepPic],
				Case when STK.Barcode IS NULL THEN DD.StockCode ELSE STK.Barcode END AS StockCode,
				SHPC.ContainerNo as [ShipContainer],
				SHPC.IndentNumber as [ShipIndentNo],
				SHPC.SealNumber as [SealNo],
				DD.StockDescription,
				DD.Comments,
				E.EntityID,
				E.Company,
				E.Accountnum,
				DM.DocNo, 
				DM.DateCompleted, 
				DM.DeliveryDate,
				DM.Delivery,
				LP.Value AS [Unit],
				DD.Qty AS [Qty Expected],
				sum(ISNULL(CD.Qty,0)) AS [Received],
				ISNULL(DD.DivisionID, DM.DivisionID) AS [DivisionID],
				LL.Value AS [IntoContainer],
				DD.ContainerID,
				STK.DefaultBinName as [Bin],
				DM.ClientPO  AS [Ref], 
				DM.DocType,
				DM.PreviousDocID,
				STK.Barcode,
				STK.RequiresBatchNo,
				STK.RequiresScanning
			FROM CREDITOR_DETAIL DD
			LEFT JOIN (SELECT DocID, DocType, DocNo, EntityID, DateCompleted, DeliveryDate, DateCreated, DueDate , DivisionID, PreviousDocID, ClientPO, DocStatus, Descr ,Memo, Delivery, SalesRepID  FROM CREDITOR_MASTER ) DM
				ON DD.DocID = DM.DocID
			LEFT JOIN (SELECT DocID, DocNo, DocType, ClientPO, PreviousDocID FROM CREDITOR_MASTER WHERE DocType = ('Goods Received Note')) CM 
				ON DM.PreviousDocID = CM.DocID OR CM.PreviousDocID = DM.DocID OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID) OR CM.DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID IN (SELECT PreviousDocID FROM CREDITOR_MASTER WHERE DocID = DM.PreviousDocID))
			LEFT JOIN (SELECT  DocID, StockID, sum(Qty) as [Qty] FROM CREDITOR_DETAIL GROUP BY DocID, StockID) CD
				ON CM.DocID = CD.DocID AND  DD.StockID = CD.StockID
			LEFT JOIN (SELECT StockID, IsTangible, PurchasedBy, Barcode, DefaultBinName,RequiresBatchNo,RequiresScanning  FROM AccStock) STK
				ON DD.StockID = STK.StockID 
			LEFT JOIN Lookup LP
				ON STK.PurchasedBy = LP.LookupID 
			LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E
				ON DM.EntityID = E.EntityID
			LEFT JOIN LinkLookup LL 
				ON DD.ContainerID = LL.LinkLookupID 
			LEFT JOIN (SELECT * FROM SHIPPING_CONTAINER ) SHPC
				ON DD.ShippingDocID = ShPC.ShippingContainerID 
			LEFT JOIN (SELECT StaffID, Firstname + ' ' + Surname as [ProcurementRep],StaffPicture as [ProcurementRepPic] FROM Staff ) SR
				ON DM.SalesRepID = SR.StaffID 
			WHERE DM.DocType = ('Purchase Order')
			AND STK.IsTangible = 1 
			AND DM.DocStatus <> 'Open'
			/********FILTERING****************/
			AND LL.LinkedTo in (SELECT DivisionID FROM UserDivisions where UserID = @UserID) 
			AND (isnull(@FilterDocID,0) = 0 OR DM.DocID = @FilterDocID)
			AND (isnull(@FilterSupplierID,0) = 0 OR E.EntityID = @FilterSupplierID)
			AND (isnull(@FilterSupplierAccountNumber,'') = '' OR E.accountnum  like '%'+ @FilterSupplierAccountNumber + '%')
			AND (isnull(@FilterSupplierName,'') = '' OR E.Company  like '%' + @FilterSupplierName + '%' OR DM.ClientPO LIKE '%' + @FilterSupplierName +'%')
			AND (isnull(@FilterDocumentNumber,0) = 0 OR convert(varchar,DM.DocNo)  like '%' + Convert(varchar,@FilterDocumentNumber) + '%' OR DM.ClientPO LIKE '%' + Convert(varchar,@FilterDocumentNumber) + '%')
			AND (isnull(@FilterContainerID,0) = 0 OR LL.LinkLookupID = @FilterContainerID)
			AND (isnull(@FilterContainer,'') = '' OR LL.Value like  '%' + @FilterContainer  + '%')
			AND (@FilterDeliveryFromDate is null OR DM.DeliveryDate>=@FilterDeliveryFromDate)
			AND (@FilterDeliveryToDate is null OR DM.DeliveryDate<=@FilterDeliveryToDate)
			/********FILTERING****************/
			GROUP BY 
			DD.LineID,
				DD.DocID,
				DD.Stockid,
				DM.DocStatus,
				DM.ClientPO,
				DM.DateCreated,
				DM.DueDate,
				DM.Descr,
				DM.Memo,
				SR.[ProcurementRep],
				SR.ProcurementRepPic,
				DD.StockCode,
				SHPC.ContainerNo,
				SHPC.IndentNumber,
				SHPC.SealNumber ,
				DD.StockDescription,
				DD.Comments,
				E.EntityID,
				E.Company,
				E.Accountnum,
				DM.DocNo, 
				DM.DateCompleted, 
				DM.DeliveryDate,
				DM.Delivery,
				LP.Value,
				DD.Qty,
				ISNULL(DD.DivisionID, DM.DivisionID),
				LL.Value,
				DD.ContainerID,
				DM.ClientPO ,
				DM.DocType,
				DM.PreviousDocID,
				STK.Barcode,
				STK.DefaultBinName,
				STK.RequiresBatchNo,
				STK.RequiresScanning
			) A
	GROUP BY A.Company,  A.[IntoContainer],[ShipContainer],[ShipIndentNo],	[SealNo], A.DocStatus, A.ClientPO, A.Descr, A.Memo, A.Accountnum, A.Delivery,
	A.DateCreated, A.DueDate, A.[ProcurementRep], A.ProcurementRepPic,
	A.LineID, A.DocID,A.DocNo, A.StockID, A.StockCode, A.StockDescription, A.Comments, A.ContainerID, A.Bin,		A.RequiresBatchNo,
		A.RequiresScanning, A.DivisionID
	HAVING ROUND(sum([A].[Qty Expected]), 2) - ROUND(SUM([A].[Received]), 2) > 0
	Order By DocID


END




SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO