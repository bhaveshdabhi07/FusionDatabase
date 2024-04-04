SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Document_Flow_Trigger] 
(
	@TriggerDocument varchar(255),
	@TriggerDocID bigint,
	@TriggerStatus varchar(100),
	@CreatedBy int
)
AS

--Created by		:      Hal Fynn
--Created date      :      2016/09/20 14:58 
--Modified by		:      Werner Feyerabend
--Last modified     :      2024/04/03 13:46
--Comment			:	   Making machine information pull through to Xero Invoice

/* --SP Test Params
DECLARE @TriggerDocument AS varchar(255)
DECLARE @TriggerDocID AS Bigint
DECLARE @TriggerStatus AS varchar(50)
DECLARE @CreatedBy AS int
SET @TriggerDocument=  'Job' 
SET @TriggerStatus= 'Complete'
SET @CreatedBy = 1
SET @TriggerDocID =  791 --1806 --76562
*/

SET ANSI_WARNINGS OFF
SET NOCOUNT ON 

--Internal params
DECLARE @DocumentFlowID AS int 
DECLARE @NewDocumentType AS varchar(255)
DECLARE @SSQL AS varchar(8000)
DECLARE @WHERE AS varchar(8000)
DECLARE @i AS int
DECLARE @CurrentDocID AS bigint
DECLARE @NewPKID AS bigint
DECLARE @DivID AS bigint


SET @TriggerStatus = LTRIM(RTRIM(@TriggerStatus))


--For the returned IDs of newly created records
DECLARE @NewIDs AS Table
(
	IDNew bigint,
	IDTemp bigint
)


--Master Table is pouplated with the triggering doc's info, then used to insert.
IF OBJECT_ID(N'tempdb..#MasterTable', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #MasterTable
END
CREATE TABLE #MasterTable
(
	TempDocID int IDENTITY (1,1),
	DocID bigint,
	DocNo int,
	DocType varchar(255),
	DocStatus varchar(50),
	CreatedBy Int,
	SalesRepID int,
	DateCreated datetime,
	LastUpdated datetime,
	Notes varchar(4000),
	Ref varchar(100),
	Other4 varchar(100),
	Other5 varchar(100),
	Other6 varchar(100),
	EntityID int,
	EntityContactID int,
	SupplierEntityID int,
	SupplierEntityContactID int,
	ProjectID int, 
	DivisionID int, 
	Currency varchar(50),
	ROE float,
	TaxTypeID int,
	Tax float, 
	LineID bigint, 
	AddToExisting bit,
	BasedOnField varchar(8000),
	BasedOnValue varchar(8000),
	FutureDated float,
	[Delivery] bit,
	[Courier] int,
	[Address] varchar(8000),
	[City] varchar (8000),
	[Region] varchar(8000),
	[Country] varchar(8000),
	[Code] varchar(8000),
	[DeliveryDate] datetime
)      


--Detail Table is pouplated with the triggering doc's line info, then used to insert.
IF OBJECT_ID(N'tempdb..#DetailTable', N'U') IS NOT NULL 
BEGIN
	DROP TABLE #DetailTable
END
CREATE TABLE #DetailTable
(
	TempLineID int IDENTITY (1,1),
	TempDocID int,
	LineID bigint,
	DocID Bigint,
	StockID bigint, 
	StockCode varchar(255),
	StockDescription varchar(8000),
	Qty float,
	CostPriceEx float,
	PriceEx float,
	DiscPerc float,
	TaxTypeID int,
	Tax float,
	IsMarginBased bit,
	MarkupPerc float,
	WastePerc float,
	Comments varchar(1000),
	ContainerID int,
	GroupName varchar(50),
	ComponentOfLineID int,
	[Rank] int,
	SupplierID int,
	AssetID int,
	StockBatchId int,
	ProjectID int,
	PriceCategoryID int,
	EntityID int,
	SupplierEntityID int,
	DivisionID int,
	ReportCategoryID int,
	HandlingFeePerc float,
	StockType varchar(8000), 
	StockSubType varchar(8000),
	WaybillNum varchar(50),
	ETADate datetime NULL,
)

--Conditions table used for selection criteria
DECLARE @ConditionsTable TABLE
(
	ID int IDENTITY (1,1),
	FieldName varchar(50),
	Criteria varchar(5),
	Condition varchar(255),
	Operrand varchar(5)
)

--Triggers the document creation one by one (in case there are multiple rules for a single document)
SET @DocumentFlowID = 
(
	SELECT MIN(DF.DocumentFlowID) 
	FROM DocumentFlow DF
	LEFT JOIN 
	(
		SELECT 
			*
		FROM DocumentFlowLog 
		WHERE TriggerDocID = @TriggerDocID
	) DFL
		ON DF.TriggerDocument = DFL.TriggerDocument 
			AND DF.TriggerStatus = DFL.TriggerDocStatus 
		WHERE DF.TriggerDocument LIKE @TriggerDocument 
		AND DF.TriggerStatus LIKE @TriggerStatus
		AND DFL.DocumentFlowLogID IS NULL /*To prevent duplicates in the event of a document being reopened and recompleted*/
	)


WHILE @DocumentFlowID is NOT NULL
BEGIN

	DELETE FROM #MasterTable
	DELETE FROM #DetailTable
	DELETE FROM @ConditionsTable 
	DELETE FROM @NewIDs 
	SET @DivID = (SELECT ISNULL(DivisionID,0) FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID)

	/*******************************************************************************************************       
	Get the conditions for this  trigger, and form a "WHERE" clause from them:
	*******************************************************************************************************/
	SET @WHERE = ''
	SET @i = 1
	INSERT INTO @ConditionsTable
	(
		FieldName, Criteria, Condition, Operrand
	)
	SELECT 
		FieldName,
		Criteria,
		Condition,
		Operrand 
	FROM DocumentFlowCondition 
	WHERE DocumentFlowID = @DocumentFlowID

	WHILE @i <= (SELECT MAX(ID) FROM @ConditionsTable)
	BEGIN
		SET 
			@WHERE = ISNULL(@WHERE,'') + 
					 ISNULL
					 (
						(
							SELECT 
								' (convert(varchar,['+ FieldName +'])  ' + Criteria + ' ''' + ltrim(rtrim(Condition)) +	''' )' + Operrand 
							FROM @ConditionsTable 
							WHERE ID = @i
						)
						,''
					)
	SET @i = @i + 1
	END
	IF @WHERE <> '' 
	BEGIN
		SET 
			@WHERE = 
			(
				SELECT ' WHERE ' + left(@WHERE, LEN(@WHERE) - 4)
			)
	END

		

	/*******************************************************************************************************       
	Get the trigger documents details and put it into a generic Master table:
	*******************************************************************************************************/

	IF @TriggerDocument in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
	BEGIN
		INSERT INTO #MasterTable 
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, Other6,
			EntityID, EntityContactID,SupplierEntityID,SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, 
			Tax, LineID, AddToExisting,BasedOnField ,FutureDated, [Delivery],[Courier],[Address],[City],[Region],[Country],[Code]
		)
		SELECT 
			DM.DocID, 
			DM.DocNo,
			DM.DocType, 
			DM.DocStatus, 
			@CreatedBy AS [CreatedBy], 
			DM.SalesRepID  AS [SalesRepiID], 
			GETDATE() AS [DateCreated],GETDATE() AS [LastUpdated],
			DM.Memo AS [Notes], ISNULL(DM.ClientPo,'') AS [Ref], 
			DM.other4, 
			DM.other5, 
			DM.other6,
			DM.EntityID, 
			DM.AttentionOf AS [EntityContactID],  
			ES.EntityID, 
			ES.InvoiceTo,
			DM.ProjectID, 
			DM.DivisionID, 
			DM.Currency, 
			DM.ROE, 
			DM.TaxTypeID, 
			DM.Tax,
			DD.LineID, 
			DF.[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated, 
			DM.[Delivery], 
			DM.[Courier], 
			DM.[Address],
			DM.[City],
			DM.[Region],
			DM.[Country], 
			DM.[Code] 
		FROM DEBTOR_MASTER DM
		LEFT JOIN
		(
			SELECT 
				* 
			FROM DocumentFlow 
			WHERE DocumentFlowID =  @DocumentFlowID 
		)DF
			ON DM.DocType LIKE DF.TriggerDocument AND DM.DocStatus = DF.TriggerStatus
		LEFT JOIN
		(
			SELECT 
				DocID,
				LineID, 
				SupplierID 
			FROM DEBTOR_DETAIL
		)DD
			ON DM.DocID = DD.DocID 
			AND DF.ForEach = 'Line Item'
		LEFT JOIN
		(
			SELECT
				EntityID, 
				Company, 
				InvoiceTO 
			FROM Entity
		)ES
			ON DD.SupplierID = ES.EntityID
		WHERE DM.DocID =  @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL
		AND (DM.DivisionID = @DivID OR ISNULL(@DivID, 0) = 0)
	END

	IF @TriggerDocument in ('Quote', 'Cost Estimate','B2BSales') 
	BEGIN
		INSERT INTO #MasterTable 
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, 
			Other6, EntityID,EntityContactID, SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, 
			Tax, LineID, [AddToExisting],BasedOnField ,FutureDated, [Delivery],[Courier],[Address],[City],[Region],[Country],[Code],
			[DeliveryDate]
		)
		SELECT 
			DM.DocID,
			DM.DocID, 
			'Quote' AS [DocType], 
			DM.DocStatus, 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			DM.Memo AS [Notes], 
			ISNULL(DM.ClientPo,'') AS [Ref], 
			DM.accCostOther4 AS [Other4], 
			DM.accCostOther5 AS [Other5], 
			DM.accCostOther6 AS [Other6],
			DM.EntityID, 
			DM.AttentionOf AS [EntityContactID],
			ES.EntityID, 
			ES.InvoiceTo,
			DM.ProjectID, 
			DM.DivisionID, 
			DM.Currency, 
			DM.ROE, 
			DM.TaxTypeID, 
			DM.Tax,
			DD.LineID, 
			[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated, 
			DM.[Delivery],
			DM.[Courier],
			DM.[Address],
			DM.[City],
			DM.[Region],
			DM.[Country],
			DM.[Code],
			DM.DeliveryDate
		FROM COST_ESTIMATE_MASTER DM
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID)DF
			ON 'Quote' LIKE DF.TriggerDocument 
			AND DM.DocStatus = DF.TriggerStatus
		LEFT JOIN (SELECT DocID, LineID, SupplierId,ComponentOfLineID FROM COST_ESTIMATE_DETAIL) DD
			ON DM.DocID = DD.DocID 
			AND DF.ForEach = 'Line Item'
		LEFT JOIN (SELECT EntityID, Company, InvoiceTO FROM Entity) ES
			ON DD.SupplierID = ES.EntityID
		WHERE DM.DocID = @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL 
		AND (DM.DivisionID = @DivID 
		OR ISNULL(@DivID,0) = 0)
		AND ISNULL(DD.ComponentOfLineID, 0) = 0
	END

	IF @TriggerDocument IN ('Job', 'Project') 
	BEGIN
		INSERT INTO #MasterTable 
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, EntityID,	EntityContactID,
			SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID,	Tax, LineID, [AddToExisting],
			BasedOnField, FutureDated
		)
		SELECT 
			DM.ProjectID,
			DM.ProjectID, 
			@TriggerDocument AS [DocType],
			LPS.Value AS [DocStatus], 
			@CreatedBy  AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			ISNULL
			(
				DM.ProjectName, '') +
				STUFF
				(
					(
						SELECT 
							CHAR(13) + CHAR(10) + 
							'Machine Number: ' + ISNULL(MCD.MachineNumber, 'none.') + CHAR(13) + CHAR(10) +
							'Serial Number: ' + ISNULL(MCD.Serialno, 'none.') + CHAR(13) + CHAR(10) + 
							'Machine Description: ' + ISNULL(MCD.MachineDescription, 'none.') + CHAR(13) + CHAR(10) + 
							'Item Code: ' + ISNULL(ST.StockCode, 'none.') + CHAR(13) + CHAR(10)
						FROM MachineDetails MCD 
						LEFT JOIN AccStock ST
							ON ST.StockID = MCD.StockID
						LEFT JOIN JobMachine JM
							ON JM.MachineID = MCD.Machineconfigid
						WHERE DM.ProjectID = JM.JOBID
						FOR XML PATH (''), TYPE).value('.', 'nvarchar(4000)'
					), 
				1, 
				0, 
				''
			) AS [Notes],
			ISNULL(DM.ClientPo,'') AS [Ref], 
			ISNULL(DM.InvoiceEntityID, DM.EntityID), 
			DM.EntityContactID AS [EntityContactID],
			ES.EntityID, 
			ES.InvoiceTo,
			DM.ProjectID, 
			DM.DivID, 
			DM.Currency, 
			DM.ROE, 
			DM.TaxTypeID, 
			DM.Tax,
			DD.LineID, 
			[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated 
		FROM PROJECTS DM
		LEFT JOIN Lookup LPS 
			ON DM.ProjectStateID = LPS.LookupID
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON @TriggerDocument = DF.TriggerDocument AND LPS.Value LIKE DF.TriggerStatus
		LEFT JOIN (SELECT DocID, LineID, SupplierID  FROM JOB_Stock) DD
			ON DM.ProjectID = DD.DocID AND DF.ForEach = 'Line Item'
		LEFT JOIN (SELECT EntityID, Company, InvoiceTO FROM Entity) ES
			ON DD.SupplierID = ES.EntityID
		WHERE DM.ProjectID =  @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL 
		AND (DM.DivId = @DivID or ISNULL(@DivID,0) = 0 )
	END

	IF @TriggerDocument in ('Ticket')
	BEGIN
		INSERT INTO #MasterTable 
		(
			DocID, DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, Other6, 
			EntityID, EntityContactID, SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, ROE, TaxTypeID,
			Tax, LineID, AddToExisting, BasedOnField, BasedOnValue, FutureDated, [Delivery], [Courier], [Address], [City], [Region],
			[Country],[Code]
		)
		SELECT 
			T.TicketID, 
			T.TicketID, 
			'Ticket', 
			LS.[Value] AS [Status],
			@CreatedBy, 
			UserID AS [SalesRep], 
			GETDATE(), 
			GETDATE(),
			T.tMessage, 
			ISNULL(T.ticketID,''),
			NULL,
			NULL,
			NULL, 
			t.EntityID, 
			TC.EntityContactID, 
			T.SupplierID,
			NULL AS [SupplierEntityContactID], 
			T.projectID, 
			T.DivID, 
			ER.Currency, 
			ER.Rate, 
			TT.TaxTypeID, 
			TT.TaxPercentage, 
			NULL AS [LineID], 
			DF.AddToExisting, 
			DF.NamedFrom, 
			DF.FutureDated, 
			NULL AS [BasedOnValue],
			0 AS [Delivery], 
			NULL AS [Courier], 
			ISNULL(TA.Address1,'') + ISNULL(TA.Address2 + char(13),'') + ISNULL(TA.Address3 + char(13),'') AS [Address], 
			TA.City, 
			TA.[Region], 
			TA.[Country],
			TA.[Code]
		FROM Tickets T
		LEFT JOIN Lookup LS
			ON T.tStatus = LS.LookupID
		LEFT JOIN
		(
			SELECT 
				EntityID, 
				Company, 
				Accountnum, 
				InvoiceTo, 
				SalesConsID, 
				Currency,
				TaxTypeID 
			FROM Entity
		) E
			ON T.EntityID = E.EntityID 
		LEFT JOIN 
		(
			SELECT 
				TicketID, 
				MAX(EntityContactID) AS [EntityContactID]
			FROM TicketContacts 
			GROUP BY TicketID 
		) TC
			ON T.ticketID = TC.TicketID 
		LEFT JOIN ExchangeRates ER
			ON (E.Currency = ER.ExchangeRateID OR (ISNULL(E.Currency ,0) = 0 AND ER.IsDefault = 1))
		LEFT JOIN (SELECT * FROM AccTaxType ) TT
			ON (E.TaxTypeID = TT.TaxTypeID 
			OR (ISNULL(E.TaxTypeID,0) = 0 AND TT.IsDefault = 1))
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON @TriggerDocument = DF.TriggerDocument 
			AND LS.Value LIKE DF.TriggerStatus
		LEFT JOIN 
		(
			SELECT 
				TicketID, 
				MAX(TicketAddressID) AS [TicketAddressID] 
			FROM TicketAddress 
			WHERE ISNULL(isTicketLocation, 0) = 1 
			GROUP BY TicketID
		) TAM
			ON T.ticketID = TAM.TicketID 
		LEFT JOIN
		(
			SELECT 
				* 
			FROM TicketAddress
		) TA
			ON TAM.TicketAddressID = TA.TicketAddressID 
		WHERE T.ticketID = @TriggerDocID
		AND DF.DocumentFlowID IS NOT NULL 
		AND (T.DivId = @DivID OR ISNULL(@DivID, 0) = 0)
	END

	IF @TriggerDocument in ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
	BEGIN
		INSERT INTO #MasterTable
		(
			DocID, DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref,EntityID, EntityContactID, 
			Other4, Other5, Other6, SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, 
			Tax, LineID, [AddToExisting],BasedOnField ,FutureDated, [Delivery],[Courier],[Address],[City],[Region],[Country],[Code]
		)
		SELECT 
			DM.DocID, 
			DM.DocNo, 
			DM.DocType, 
			DM.DocStatus, 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated], 
			GETDATE() AS [LastUpdated],
			DM.Memo AS [Notes], 
			ISNULL(DM.ClientPo,'') AS [Ref], 
			E.EntityID, 
			E.InvoiceTo, 
			DM.CreditorOther4,
			DM.CreditorOther5,
			DM.CreditorOther6,
			DM.EntityID, 
			DM.AttentionOf AS [SupplierEntityContactID],    
			DM.ProjectID,
			DM.DivisionID, 
			DM.Currency, 
			DM.ROE, 
			DM.TaxTypeID, 
			DM.Tax,
			DD.LineID, 
			[AddToExisting], 
			DF.NamedFrom, 
			FutureDated, 
			DM.[Delivery],
			DM.[Courier],
			DM.[Address],
			DM.[City],
			DM.[Region],
			DM.[Country],
			DM.[Code]
		FROM CREDITOR_MASTER DM
		LEFT JOIN
		(
			SELECT 
				*
			FROM DocumentFlow 
			WHERE DocumentFlowID = @DocumentFlowID
		)DF
			ON DM.DocType LIKE DF.TriggerDocument 
			AND DM.DocStatus = DF.TriggerStatus
		LEFT JOIN
		(	
			SELECT 
				DocID, 
				LineID, 
				ClientID
				FROM CREDITOR_DETAIL
		) DD
			ON DM.DocID = DD.DocID AND DF.ForEach = 'Line Item'
		LEFT JOIN
		(
			SELECT 
				EntityID, 
				InvoiceTo 
				FROM Entity
		) E
			ON DD.ClientID = E.EntityID 
		WHERE DM.DocID =  @TriggerDocID
		AND DF.DocumentFlowID IS NOT NULL 
		AND (DM.DivisionID  = @DivID OR ISNULL(@DivID,0) = 0 )
	END


	IF @TriggerDocument in ('Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer') 
	BEGIN
		INSERT INTO #MasterTable
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, EntityID, EntityContactID, 
			SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, Tax, LineID, [AddToExisting], 
			BasedOnField, FutureDated
		)
		SELECT 
			DM.DocID,
			DM.DocNo, 
			DM.DocType, 
			DM.DocStatus, 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			DM.Memo AS [Notes], 
			ISNULL(DM.ClientPo,'') AS [Ref],
			DM.ClientID,
			DM.EntityContactID AS [EntityContactID],
			DM.SupplierID, 
			NULL AS [SupplierEntityContactID],   
			DM.ProjectID, 
			DM.DivisionID, 
			DM.Currency, 
			DM.ROE, 
			DM.TaxTypeID, 
			Dm.Tax,
			DM.DocID AS [LineID], 
			[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated
		FROM EXPENDITURE_MASTER DM
		LEFT JOIN
		(
			SELECT 
				* 
			FROM DocumentFlow 
			WHERE DocumentFlowID = @DocumentFlowID 
		)DF
			ON DM.DocType LIKE DF.TriggerDocument  AND DM.DocStatus = DF.TriggerStatus
		WHERE DM.DocID =  @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL 
		AND (DM.DivisionID  = @DivID or ISNULL(@DivID,0) = 0 )
	END

	IF @TriggerDocument in ('Asset') 
	BEGIN
		INSERT INTO #MasterTable
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, EntityID,	EntityContactID,
			SupplierEntityID, SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, Tax, LineID,
			[AddToExisting],BasedOnField ,FutureDated
		)
		SELECT 
			DM.AssetID, 
			DM.AssetID, 
			'Asset' AS [DocType], 
			CASE WHEN isDisposed = 1 THEN 'Disposed' ELSE 'New' END AS [DocStatus], 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			DM.Notes AS [Notes], 
			ISNULL(DM.SerialNo,'') AS [Ref],
			PA.EntityID AS [EntityID], 
			PA.EntityContactID AS [EntityContactID], 
			DM.SupplierID AS [SupplierEntityID], 
			ES.InvoiceTo AS [SupplierEntityContactID], 
			PA.ProjectID AS [ProjectID], 
			DM.DivisionID, 
			'R' AS [Currency], 
			1 AS [ROE], 
			NULL AS [TaxTypeID], 
			DM.VatPerc,
			DM.AssetID AS [LineID], 
			[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated
		FROM AccAsset DM
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON 'Asset' LIKE DF.TriggerDocument  AND  CASE WHEN isDisposed = 1 THEN 'Disposed' ELSE 'New' END = DF.TriggerStatus
		LEFT JOIN (SELECT EntityID, InvoiceTo   FROM Entity) ES
			ON DM.SupplierID = ES.EntityID 
		LEFT JOIN
		(
			SELECT
				MAX(ProjectAssetID) AS [ProjectAssetID],
				AssetID 
			FROM ProjectAsset 
			WHERE GETDATE() BETWEEN StartDate AND EndDate 
			GROUP BY AssetID 
		) PAM
			ON DM.AssetID = PAM.AssetID 
		LEFT JOIN ProjectAsset PA
			ON PAM.ProjectAssetID = PA.ProjectAssetID 
		WHERE DM.AssetID = @TriggerDocID
		AND DF.DocumentFlowID IS NOT NULL 
		AND (DM.DivisionID  = @DivID OR ISNULL(@DivID,0) = 0 )
	END


	IF @TriggerDocument IN ('Action') 
	BEGIN
		INSERT INTO #MasterTable 
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, Other6, 
			EntityID, EntityContactID,SupplierEntityID,SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, 
			Tax, LineID, AddToExisting,BasedOnField,FutureDated
		)
		SELECT 
			A.ActivityID, 
			A.ActivityID ,
			'Action', 
			LS.[Value], 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			A.Comments AS [Notes], 
			NULL AS [Ref],
			NULL AS [other4], 
			NULL AS [other5], 
			NULL AS [other6], 
			A.EntityID, 
			A.EntityContactID AS [EntityContactID],
			NULL AS [SupplierID], 
			NULL AS [SupplierContactID],
			NULL AS [ProjectID], 
			A.DivID, 
			ER.Currency, 
			ER.Rate,
			TT.TaxTypeID, 
			TT.TaxPercentage,
			A.ActivityID AS [LineID], 
			DF.[AddToExisting], 
			DF.NamedFrom, 
			DF.FutureDated
		FROM Activity A
		LEFT JOIN (SELECT * FROM lookup) LS
			ON A.ActivityOutcomeID = Ls.LookupID 
		LEFT JOIN (SELECT EntityID, TaxTypeID,Currency FROM Entity) E
			ON A.EntityID = E.EntityID 
		LEFT JOIN AccTaxType TT
			ON E.TaxTypeID = TT.TaxTypeID 
		LEFT JOIN ExchangeRates ER
			ON E.Currency = ER.ExchangeRateID 
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON 'Action' LIKE DF.TriggerDocument AND LS.Value LIKE DF.TriggerStatus
		WHERE A.ActivityID =  @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL 
		AND (A.DivID = @DivID or ISNULL(@DivID,0) = 0 )
	END


	IF @TriggerDocument in ('Call Log') 
	BEGIN
		INSERT INTO #MasterTable
		(
			DocID, DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, Other6, 
			EntityID, EntityContactID,SupplierEntityID,SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, Tax, 
			LineID, AddToExisting,BasedOnField,FutureDated
		)
		SELECT 
			CL.CallLogID,
			CL.CallLogID,
			'Call Log', 
			LS.Value, 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			CL.calldescription AS [Notes], 
			CL.CallSubject AS [Ref],
			NULL AS [other4], 
			NULL AS [other5], 
			NULL AS [other6], 
			E.EntityID, 
			CL.EntityContactID AS [EntityContactID],   
			NULL AS [SupplierID],
			NULL AS [SupplierContactID],
			CL.ProjectID AS [ProjectID], 
			CL.DivID,
			ER.Currency,
			ER.Rate, 
			TT.TaxTypeID, 
			TT.TaxPercentage,
			CL.CallLogID AS [LineID], 
			DF.[AddToExisting], 
			DF.NamedFrom,
			DF.FutureDated
		FROM CallLog CL
		LEFT JOIN Lookup LS
			ON CL.BusResID = LS.LookupID 
		LEFT JOIN (SELECT EntityContactID, EntityId FROM EntityContact) EC
			ON CL.EntityContactID = EC.EntityContactID
		LEFT JOIN (SELECT EntityID, TaxTypeID,Currency FROM Entity) E
			ON EC.EntityID = E.EntityID 
		LEFT JOIN AccTaxType TT
			ON E.TaxTypeID = TT.TaxTypeID 
		LEFT JOIN ExchangeRates ER
			ON E.Currency = ER.ExchangeRateID 
		LEFT JOIN (SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON 'Call Log' LIKE DF.TriggerDocument AND LS.Value LIKE DF.TriggerStatus
		WHERE CL.CallLogID  =  @TriggerDocID
		AND DF.DocumentFlowID is NOT NULL 
		AND (CL.DivID   = @DivID or ISNULL(@DivID,0) = 0)
	END


	IF @TriggerDocument IN ('Opportunity') 
	BEGIN
		INSERT INTO #MasterTable
		(
			DocID,DocNo, DocType, DocStatus, CreatedBy, SalesRepID, DateCreated, LastUpdated, Notes, Ref, Other4, Other5, Other6, 
			EntityID, EntityContactID,SupplierEntityID,SupplierEntityContactID, ProjectID, DivisionID, Currency, Roe, TaxTypeID, Tax, 
			LineID, AddToExisting,BasedOnField, FutureDated
		)
		SELECT 
			O.OpportunityID, 
			O.OpportunityID,
			'Opportunity', 
			LS.Value, 
			@CreatedBy AS [CreatedBy], 
			@CreatedBy AS [SalesRepiID], 
			GETDATE() AS [DateCreated],
			GETDATE() AS [LastUpdated],
			O.Notes AS [Notes], 
			O.Product AS [Ref],
			NULL AS [other4], 
			NULL AS [other5], 
			NULL AS [other6], 
			E.EntityID, 
			EC.EntityContactID AS [EntityContactID],
			NULL AS [SupplierID], 
			NULL AS [SupplierContactID],
			NULL AS [ProjectID], 
			O.DivisionID, 
			ER.Currency, 
			ER.Rate, 
			TT.TaxTypeID, 
			TT.TaxPercentage,
			O.OpportunityID AS [LineID],
			DF.[AddToExisting], 
			DF.NamedFrom,
			DF.FutureDated
		FROM Opportunities O
		LEFT JOIN 
		(
			SELECT 
				MAX(logID) AS [LogID], 
				oppertunityID 
			FROM OppertunityStatusLog 
			WHERE oppertunityID = @TriggerDocID 
			GROUP BY oppertunityID
		) OSL
			ON O.OpportunityID = OSL.oppertunityID 
		LEFT JOIN OppertunityStatusLog OSL2
			ON OSL.LogID = OSL2.LogID 
		LEFT JOIN Lookup LS
			ON OSL2.StatusID  = Ls.LookupID 
		LEFT JOIN (SELECT TOP 1 ContactID FROM OpportunitiesContacts WHERE OpportunityID = @TriggerDocID) OC
			ON OC.ContactID IS NOT NULL
		LEFT JOIN (SELECT EntityContactID, EntityId FROM EntityContact) EC
			ON OC.ContactID = EC.EntityContactID
		LEFT JOIN (SELECT EntityID, TaxTypeID, Currency FROM Entity) E
			ON O.EntityID = E.EntityID 
		LEFT JOIN AccTaxType TT
			ON E.TaxTypeID = TT.TaxTypeID 
		LEFT JOIN ExchangeRates ER
			ON E.Currency = ER.ExchangeRateID 
		LEFT JOIN(SELECT * FROM DocumentFlow WHERE DocumentFlowID =  @DocumentFlowID )DF
			ON 'Opportunity' LIKE DF.TriggerDocument AND LS.Value LIKE DF.TriggerStatus
		WHERE O.OpportunityID =  @TriggerDocID
		AND DF.DocumentFlowID IS NOT NULL 
		AND (O.DivisionID = @DivID OR ISNULL(@DivID,0) = 0)
	END


	/*******************************************************************************************************       
	Get the trigger document's line item details and put it into a generic line table:
	*******************************************************************************************************/
	
	IF @TriggerDocument IN ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
	BEGIN
		INSERT INTO #DetailTable 
		(
			LineID, DocID, StockID, StockCode,  StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, 
			IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID,
			AssetID, StockBatchId,ProjectID,StockType, StockSubType,PriceCategoryID,DivisionID,ReportCategoryID,HandlingFeePerc
		)  
		SELECT 
			DD.LineID, 
			DD.DocID, 
			DD.StockID, 
			DD.StockCode, 
			DD.StockDescription, 
			DD.Qty, 
			DD.CostPriceEx, 
			DD.PriceEx, 
			DD.DiscPerc,
			DD.TaxTypeID, 
			DD.Tax, 
			DD.IsMarginBased, 
			DD.MarkupPerc, 
			DD.WastePerc, 
			DD.Comments, 
			DD.ContainerID, 
			DD.GroupName, 
			DD.ComponentOfLineID, 
			DD.[Rank], 
			DD.SupplierID, 
			DD.AssetID,
			DD.StockBatchID, 
			DD.ProjectID, 
			LST.[Value], 
			LSST.[Value],
			DD.PriceCategoryID,
			DD.DivisionID,
			DD.ReportCategoryID,
			DD.HandlingFeePerc
		FROM DEBTOR_DETAIL DD
		LEFT JOIN AccStock STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID
		LEFT JOIN #MASTERTABLE MT
			ON DD.docID = MT.DocID AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0)
		WHERE DD.DocID = @TriggerDocID 
		AND ISNULL(DD.ComponentOfLineID,0) = 0
	END

	IF @TriggerDocument in ('Quote', 'Cost Esitmate Detail','B2BSales') 
	BEGIN
		INSERT INTO #DetailTable
		(
			LineID, DocID, StockID, StockCode, StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, 
			MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID, AssetID, 
			StockBatchId, ProjectID, StockType, StockSubType, PriceCategoryID, DivisionID, ReportCategoryID, HandlingFeePerc, ETADate
		)
		SELECT 
			DD.LineID, 
			DD.DocID, 
			DD.StockID, 
			DD.StockCode, 
			DD.StockDescription, 
			DD.Qty, 
			DD.CostPriceEx, 
			DD.PriceEx, 
			DD.DiscPerc,
			DD.TaxTypeID, 
			DD.Tax, 
			DD.IsMarginBased, 
			DD.MarkupPerc, 
			DD.WastePerc, 
			DD.Comments, 
			DD.ContainerID, 
			DD.GroupName, 
			DD.ComponentOfLineID, 
			DD.[Rank], 
			DD.SupplierID, 
			DD.AssetID, 
			DD.StockBatchID, 
			DD.ProjectID, 
			LST.[Value], 
			LSST.[Value],
			DD.PriceCategoryID,
			DD.DivisionID,
			DD.ReportCategoryID,
			DD.HandlingFeePerc, 
			DD.ETADate
		FROM COST_ESTIMATE_DETAIL DD
		LEFT JOIN AccStock STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID     
		WHERE DD.DocID = @TriggerDocID 
		AND ISNULL(DD.ComponentOfLineID, 0) = 0
	END

	IF @TriggerDocument in ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
	BEGIN
		INSERT INTO #DetailTable
		(
			LineID, DocID, StockID, StockCode, StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, 
			MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID, AssetID, 
			StockBatchId,ProjectID,StockType, StockSubType,PriceCategoryID,DivisionID,ReportCategoryID,HandlingFeePerc
		)
		SELECT 
			DD.LineID, 
			DD.DocID, 
			DD.StockID, 
			DD.StockCode, 
			DD.StockDescription, 
			DD.Qty, 
			DD.PriceEx, 
			DD.PriceEx, 
			DD.DiscPerc,
			DD.TaxTypeID, 
			DD.Tax, 
			0 AS [IsMarginBased], 
			0 AS [MarkupPerc], 
			0 AS [WastePerc], 
			DD.Comments, 
			DD.ContainerID, 
			DD.GroupName, 
			DD.ComponentOfLineID, 
			DD.[Rank], 
			DD.ClientID, 
			DD.AssetID, 
			DD.StockBatchID, 
			DD.ProjectID, 
			LST.[Value], 
			LSST.[Value],
			DD.PriceCategoryID,
			DD.DivisionID,
			DD.ReportCategoryID, 
			0 AS [HandlingFeePerc]
		FROM CREDITOR_DETAIL DD
		LEFT JOIN AccStock STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID     
		WHERE DD.DocID = @TriggerDocID
	END    

	IF @TriggerDocument in ('Job', 'Project') 
	BEGIN
		INSERT INTO #DetailTable
		(
			LineID, DocID, StockID, StockCode, StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, 
			MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID,	AssetID, StockBatchId,
			ProjectID, StockType, StockSubType, PriceCategoryID, DivisionID, ReportCategoryID, HandlingFeePerc, WaybillNum
		)
		SELECT 
			DD.LineID, 
			DD.DocID, 
			DD.StockID, 
			DD.StockCode, 
			DD.StockDescription, 
			ISNULL(DD.ActQTY, DD.QTY), 
			DD.CostPriceEx, 
			DD.PriceEx, 
			DD.DiscPerc,
			DD.TaxTypeID, 
			DD.Tax, 
			DD.IsMarginBased, 
			DD.MarkupPerc, 
			DD.WastePerc, 
			DD.Comments, 
			DD.ContainerID, 
			DD.GroupName, 
			DD.ComponentOfLineID, 
			DD.[Rank], 
			DD.SupplierID, 
			DD.AssetID, 
			DD.StockBatchID, 
			DD.DocID, 
			LST.[Value], 
			LSST.[Value],
			DD.PriceCategoryID,
			DD.DivisionID,
			DD.ReportCategoryID,
			0 AS [HandlingFeePerc], 
			P.ClientPO
		FROM Job_Stock DD
		LEFT JOIN AccStock STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID     
		LEFT JOIN Projects P
			ON P.ProjectID = DD.DocID
		WHERE DD.DocID =  @TriggerDocID
	END


	IF @TriggerDocument IN ('Asset') 
	BEGIN
		INSERT INTO #DetailTable 
		(
			LineID, DocID, StockID, StockCode, StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, 
			IsMarginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID,
			AssetID, StockBatchId, ProjectID, StockType, StockSubType, PriceCategoryID, DivisionID, ReportCategoryID, HandlingFeePerc
		)
		SELECT 
			DD.AssetID, 
			DD.AssetID, 
			DD.StockID, 
			STK.StockCode, 
			STK.StockDescription, 
			1 AS [Qty], 
			DD.Cost, 
			DD.Cost,  
			0 AS [DiscPerc],
			NULL AS [TaxTypeID], 
			DD.VatPerc, 
			0 AS [IsMarginBased], 
			0 AS [MarkupPerc], 
			0 AS [WastePerc], 
			DD.Notes, 
			NULL AS [ContainerID], 
			NULL AS [GroupName], 
			NULL AS [ComponentOfLineID], 
			1 AS [Rank],  
			NULL AS [SupplierID], 
			DD.AssetID, 
			NULL AS [StockBatchID], 
			NULL AS [ProjectID], 
			LST.Value, 
			LSST.Value, 
			NULL AS [PriceCategoryID],
			DD.DivisionID, 
			DD.ReportCategoryID, 
			0 AS [HandlingFeePerc]
		FROM AccAsset DD
		LEFT JOIN (SELECT * FROM AccStock) STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID     
		WHERE DD.DocID =  @TriggerDocID
	END

	IF @TriggerDocument in ('Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer') 
	BEGIN
		INSERT INTO #DetailTable 
		(
			LineID, DocID, StockID, StockCode,  StockDescription, Qty, CostPriceEx, PriceEx,DiscPerc, TaxTypeID, Tax, IsMarginBased, 
			MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID,	AssetID, 
			StockBatchId, ProjectID, StockType, StockSubType, PriceCategoryID, DivisionID, ReportCategoryID, HandlingFeePerc
		)
		SELECT 
			DD.DocID, 
			DD.DocID, 
			DD.StockID, 
			DD.StockCode, 
			DD.StockDescription, 
			DD.Qty, 
			DD.CostPriceEx, 
			DD.PriceEx, 
			0 AS [DiscPerc],
			DD.TaxTypeID, 
			DD.Tax, 
			0 AS [IsMarginBased], 
			0 AS [MarkupPerc], 
			0 AS [WastePerc], 
			DD.Comments, 
			DD.FromContainerID,
			null AS [GroupName], 
			null AS [ComponentOfLineID], 
			1 AS [Rank], 
			DD.SupplierID, 
			DD.AssetID, 
			DD.StockBatchID, 
			DD.ProjectID, 
			LST.[Value], 
			LSST.[Value],
			DD.PriceCategoryID,
			DD.DivisionID,
			DD.ReportCategoryID, 
			0 AS [HandlingFeePerc]
		FROM EXPENDITURE_MASTER DD
		LEFT JOIN AccStock STK
			ON DD.StockID = STK.StockID
		LEFT JOIN Lookup LST 
			ON STK.StockType = LST.LookupID
		LEFT JOIN LinkLookup LSST 
			ON STK.SubTypeID = LSST.LinkLookupID     
		WHERE DD.DocID =  @TriggerDocID
	END

	IF @TriggerDocument in ('Call Log', 'Opportunity', 'Action') 
	BEGIN
		--No real detail lines, but this SP needs to have line items for each master doc to be able to process correctly.
		INSERT INTO #DetailTable 
		(
			LineID, DocID, Comments,ProjectID
		)
		SELECT 
			MT.DocID, 
			MT.DocId, 
			MT.Notes AS [comments],
			MT.ProjectID  
		FROM #MasterTable MT
		WHERE MT.DocID =  @TriggerDocID
		AND MT.DocType = @TriggerDocument 
	END


	/*******************************************************************************************************       
	Filter the Detail table based on the WHERE clause
	*******************************************************************************************************/
	IF @WHERE <> '' 
	BEGIN
		SET @SSQL = 'DELETE FROM #DetailTable WHERE TempLineID NOT IN (SELECT TempLineID FROM #DetailTable '  + @WHERE + ')'
		EXEC (@SSQL)
	END


	/*******************************************************************************************************       
	Set the "based on" value that will be the cornerstone of the new record
	*******************************************************************************************************/

	UPDATE #MasterTable SET
	BasedOnValue = 
	CASE BasedOnField 
		WHEN 'Comments' THEN DT.Comments
		WHEN 'Notes' THEN MT.Notes
		WHEN 'Stock Code' THEN DT.StockCode
		WHEN 'Stock Description' THEN DT.StockDescription
		WHEN 'Group Name' THEN  DT.GroupName
		WHEN 'Reference' THEN MT.Ref
		WHEN 'Stock Type' THEN DT.StockType
		WHEN 'Stock Sub Type' THEN DT.StockSubType
		WHEN 'Client' THEN (SELECT Top 1 Company from Entity WHERE entityid = MT.EntityID)
		WHEN 'Supplier' THEN (SELECT Top 1 Company from Entity WHERE entityid = MT.SupplierEntityID)
		WHEN 'Project Name' THEN (SELECT Top 1 ProjectName from Projects  WHERE ProjectID = MT.ProjectID)
		WHEN 'Project Number' THEN (SELECT Top 1 ProjectNum from Projects  WHERE ProjectID = MT.ProjectID)
	END COLLATE database_default
	FROM #MasterTable MT
	LEFT JOIN #DetailTable DT
		ON MT.DocID = DT.DocID 
		AND MT.DocType = @TriggerDocument 
		AND (MT.LineID = DT.LineID 
		OR ISNULL(MT.LineID,0) = 0 )
	
	DELETE FROM #MasterTable WHERE BasedOnValue IS NULL -- AND DocType not in ('Call Log', 'Opportunity', 'Action')


	/*******************************************************************************************************       
	Use the generic MASTER  tables to insert data into the target section's MASTER tables, then do the same for the DETAIL tables:
	*******************************************************************************************************/
	
	SET @CurrentDocID = 0
	SET @NewDocumentType = (SELECT NewDocument FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID)
	SET @CurrentDocID = (SELECT MIN(TempDocID) FROM #MasterTable WHERE TempDocID is NOT NULL AND  TempDocID > ISNULL(@CurrentDocID,0))
	--Step through each document to be created individually. 
	WHILE @CurrentDocID is NOT NULL
	BEGIN  
		IF @NewDocumentType in ('Asset') 
		BEGIN  
		 
			INSERT INTO AccAsset
			(
				StockID, DateAquired, SerialNo, Notes, DocID, DepRate,DivisionID, DateCreated, CreatedBy, AssetTypeID, IsDisposed,
				ActualDateAcquired, SupplierID
			)
			OUTPUT INSERTED.[AssetID], @CurrentDocID 
			INTO @NewIDs
			SELECT  
				DT.StockID, 
				DATEADD(MONTH, ISNULL(MT.FutureDated,0), MT.DateCreated), 
				MT.BasedONValue, 
				MT.Notes, 
				CASE WHEN @TriggerDocument = 'Supplier Invoice' THEN MT.DocID ELSE NULL END,
				0,
				MT.DivisionID,
				MT.DateCreated,
				MT.CreatedBy,
				STK.StockType,
				0,MT.DateCreated,
				MT.SupplierEntityID 
			FROM #MasterTable MT 
			LEFT JOIN (SELECT DocID, MIN(StockID) AS [StockID]FROM #DetailTable GROUP BY DocID ) DT
				ON MT.DocID = DT.DocID 
			LEFT JOIN (SELECT StockID, StockType FROM AccStock) STK
				ON DT.StockID = STK.StockID
			LEFT JOIN (SELECT * FROM AccAsset WHERE ISNULL(isDisposed,0) = 0) A
				ON  A.SerialNo LIKE MT.BasedOnValue COLLATE database_default
			WHERE MT.TempDocID = @CurrentDocID
			AND A.AssetID IS NULL
			AND ISNULL( MT.BasedOnValue,'') <> ''
			
			--Get the existing Master doc
			INSERT INTO @NewIDs
			(
				IDNew, IDTemp
			)
			SELECT 
				DM.DocID, 
				@CurrentDocID
			FROM #MasterTable MT 
			LEFT JOIN 
			(
				SELECT 
					MAX(AssetID) AS [DocID],  
					DivisionID, 
					SerialNo  
				FROM AccASSET  
				WHERE ISNULL(IsDisposed, 0) = 0  
				GROUP BY DivisionID,SerialNo
			) DM
				ON  MT.DivisionID = DM.DivisionID 
				AND MT.BasedOnValue LIKE DM.SerialNo 
			COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.AddToExisting = 1
			AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)

			--Link the asset to the client
			INSERT INTO ProjectAsset 
			(
				AssetID, EntityID, StartDate, EndDate,ContainerID, DivID,EntityContactID
			) 
			SELECT
				N.IDNew, 
				MT.EntityID, 
				GETDATE(), 
				'9999/12/31', 
				LLC.ContainerID, 
				MT.DivisionID, 
				MT.EntityContactID
			FROM #MasterTable MT
			LEFT JOIN @NewIDs N
				ON MT.TempDocID = N.IDTemp 
			LEFT JOIN (SELECT Distinct AssetID, EntityID FROM ProjectAsset) PA
				ON N.IDNew = PA.AssetID AND MT.EntityID = PA.EntityID 
			LEFT JOIN
			(
				SELECT 
					MIN(LinkLookupID) AS [ContainerID], 
					LinkedTo 
				FROM LinkLookup 
				WHERE Class LIKE 'StockContainer' 
				GROUP BY LinkedTo
			) LLC
				ON MT.DivisionID = LLC.LinkedTo
			WHERE MT.TempDocID = @CurrentDocID
			AND PA.AssetID IS NULL		

			--No detail tables, so no need to write detail lines
		END


		IF @NewDocumentType IN ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
		BEGIN 
			--Create new Master Doc 
			INSERT INTO DEBTOR_MASTER
			(
				CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, SalesRepID, LastUpdated, ProjectID, 
				DivisionID, Currency, ROE, TaxTypeID, Tax, AttentionOf, CEDocID, ClientPo, other4, other5, other6, PreviousDocID, 
				[Delivery],[Courier],[Address],[City],[Region],[Country],[Code],DueDate,ETA
			)       
			OUTPUT INSERTED.[DocID], @CurrentDocID 
			INTO @NewIDs
			SELECT  
				MT.CreatedBy, 
				GETDATE(), 
				DATEADD(MONTH, ISNULL(MT.FutureDated,0),
				MT.DateCreated), 
				MT.EntityID, 
				@NewDocumentType, 
				CASE WHEN @NewDocumentType in ('Sales Order') 
					THEN /*'Accepted'*/ 'Open' ELSE 'Open' END, 
				MT.Notes, 
				MT.CreatedBy,
				GETDATE(),
				MT.ProjectID, 
				MT.DivisionID,
				MT.Currency, 
				MT.ROE, 
				MT.TaxTypeID, 
				MT.Tax,
				MT.EntityContactID, 
				CASE WHEN @TriggerDocument in ('Cost Estimate', 'Quote') 
					THEN MT.DocID ELSE Null END AS [CEDocID],
				MT.BasedOnValue,
				MT.Other4,
				MT.Other5,
				MT.Other6,
				CASE WHEN @TriggerDocument in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
					THEN MT.DocID ELSE Null END AS [PreviousDocID],
				MT.[Delivery], 
				MT.[Courier], 
				MT.[Address], 
				MT.[City], 
				MT.[Region], 
				MT.[Country],
				MT.[Code],
				MT.DeliveryDate,
				MT.DeliveryDate
			FROM #MasterTable MT 
			LEFT JOIN 
			(
				SELECT MAX(DocID) AS [DocID], EntityID,  DivisionID, ClientPO 
				FROM DEBTOR_MASTER 
				WHERE DocType = @NewDocumentType 
				AND DocStatus IN ('Open')  
				GROUP BY 
					EntityID, 
					DivisionID, 
					ClientPO
			) DM
				ON MT.EntityID = DM.EntityID  
				AND MT.DivisionID = DM.DivisionID 
				AND ISNULL(MT.BasedOnValue,'') LIKE ISNULL(DM.ClientPO ,'') COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND 
			CASE 
				WHEN ISNULL(MT.AddToExisting, 0) = 0 
					THEN 0 
				ELSE CASE 
				WHEN ISNULL(MT.AddToExisting, 0) = 1 
				AND ISNULL(DM.DocID, 0) = 0 
					THEN 0 
				ELSE 1 
				END 
			END = 0 

			--Get the existing Master doc
			INSERT INTO @NewIDs
			(
				IDNew, IDTemp
			)
			SELECT 
				DM.DocID, 
				@CurrentDocID
			FROM #MasterTable MT 
			LEFT JOIN
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID,  
					DivisionID, 
					ClientPO 
				FROM DEBTOR_MASTER 
				WHERE DocType = @NewDocumentType AND DocStatus in ('Open')
				GROUP BY 
					EntityID, 
					DivisionID, 
					ClientPO
			) DM
			ON MT.EntityID = DM.EntityID  
			AND MT.DivisionID = DM.DivisionID 
			AND MT.BasedOnValue LIKE DM.ClientPO COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.AddToExisting = 1
			AND @CurrentDocID NOT IN (SELECT IDTemp  FROM @NewIDs)
							
			--Create Doc Details
			INSERT INTO DEBTOR_DETAIL 
			(
				DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, DiscPerc, TaxTypeID, 
				Tax, IsMArginBased, MarkupPerc,	WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID,
				ClientID, ProjectID, DivisionID, ReportCategoryID, AssetID, StockBatchID, HandlingFeePerc, WaybillNum, ETADate
			)  
			SELECT 
				N.IDNew AS [NewID], 
				DD.StockID, 
				DD.StockCode, 
				DD.StockDescription, 
				DD.Qty, 
				DD.PriceCategoryID, 
				DD.CostPriceEx, 
				DD.PriceEx, 
				DD.DiscPerc, 
				DD.TaxTypeID, 
				DD.Tax, 
				DD.IsMArginBased, 
				DD.MarkupPerc,
				DD.WastePerc, 
				DD.Comments, 
				DD.ContainerID, 
				DD.GroupName, 
				NULL AS [ComponentOfLineID], 
				DD.[Rank], 
				CASE WHEN DD.SupplierID = 0 THEN NULL ELSE DD.SupplierID END, 
				DD.EntityID,
				DD.ProjectID,
				DD.DivisionID,
				DD.ReportCategoryID,
				DD.AssetID, 
				DD.StockBatchID,
				DD.HandlingFeePerc,
				DD.WaybillNum,
				DD.ETADate
			FROM #DetailTable DD 
			LEFT JOIN #MasterTable MT
				ON DD.DocID = MT.DocID 
				AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0)
			LEFT JOIN @NewIDs N
				ON MT.TempDocID = N.IDTemp 
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.TempDocID IS NOT NULL
		END

		IF @NewDocumentType IN ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
		BEGIN  
			--Create new Master doc
			INSERT INTO CREDITOR_MASTER
			(
				CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, Memo, SalesRepID, LastUpdated,  
				ProjectID, DivisionID, Currency, ROE, TaxTypeID, Tax, AttentionOf, ClientPo, CreditorOther4, CreditorOther5, 
				CreditorOther6, PreviousDocID, [Delivery],[Courier],[Address],[City],[Region],[Country],[Code]
			)    
			OUTPUT INSERTED.[DocID], @CurrentDocID INTO @NewIDs
			SELECT 
				MT.CreatedBy, 
				GETDATE(), 
				DATEADD(month, ISNULL(MT.FutureDated,0), 
				MT.DateCreated), 
				MT.SupplierEntityID, 
				@NewDocumentType, 
				'Open', 
				MT.Notes, 
				MT.CreatedBy,  
				GETDATE(),
				MT.ProjectID, 
				MT.DivisionID, 
				MT.Currency, 
				MT.ROE, 
				MT.TaxTypeID, 
				MT.Tax, 
				MT.SupplierEntityContactID, 
				MT.BasedOnValue, 
				MT.Other4, 
				MT.Other5, 
				MT.Other6, 
				CASE WHEN @TriggerDocument IN('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note')  
				THEN MT.DocID 
				ELSE Null END,
				MT.[Delivery], 
				MT.[Courier], 
				MT.[Address], 
				MT.[City], 
				MT.[Region], 
				MT.[Country], 
				MT.[Code]
			FROM #MasterTable MT 
			LEFT JOIN
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID, 
					ProjectID, 
					DivisionID, 
					ClientPO 
				FROM CREDITOR_MASTER 
				WHERE DocType = @NewDocumentType 
				AND DocStatus = 'Open'
				GROUP BY  
					EntityID, 
					ProjectID,
					DivisionID,
					ClientPO
			) DM
			ON MT.EntityID = DM.EntityID AND MT.DivisionID = DM.DivisionID AND MT.BasedOnValue LIKE DM.ClientPO COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND CASE 
					WHEN ISNULL(MT.AddToExisting,0) = 0 
					THEN 0 
					ELSE CASE 
						WHEN ISNULL(MT.AddToExisting,0) = 1 AND ISNULL(DM.DocID,0) = 0 
						THEN 0 
						ELSE 1 
						END 
				END = 0 

			--Get the existing Master doc

			INSERT INTO @NewIDs 
			(
				IDNew, IDTemp
			)
			SELECT 
				DM.DocID, 
				@CurrentDocID
			FROM #MasterTable MT 
			LEFT JOIN
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID,  
					DivisionID, 
					ClientPO 
				FROM CREDITOR_MASTER 
				WHERE DocType = @NewDocumentType 
				AND DocStatus IN('Open') 
				GROUP BY 
					EntityID, 
					DivisionID,
					ClientPO
			) DM
				ON MT.EntityID = DM.EntityID 
				AND MT.DivisionID = DM.DivisionID 
				AND MT.BasedOnValue LIKE DM.ClientPO COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.AddToExisting = 1
			AND @CurrentDocID NOT IN (SELECT IDTemp  FROM @NewIDs)
			
			--Create Doc Details
			INSERT INTO CREDITOR_DETAIL
			(
				DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax,  
				Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], ClientID, ProjectID, DivisionID, ReportCategoryID, 
				AssetID, StockBatchID, HandlingFeePerc 
			)   
			SELECT 
				N.IDNew AS [NewID],
				DD.StockID, 
				DD.StockCode, 
				DD.StockDescription, 
				DD.Qty / ISNULL(STK.SoldByToPurchasedByRatio, 1), 
				DD.PriceCategoryID, 
				DD.CostPriceEx, 
				DD.CostPriceEx, 
				DD.DiscPerc, 
				DD.TaxTypeID, 
				DD.Tax,
				DD.Comments, 
				DD.ContainerID, 
				DD.GroupName, 
				NULL AS [ComponentOfLineID], 
				DD.[Rank],  
				MT.EntityID, 
				DD.ProjectID, 
				DD.DivisionID, 
				DD.ReportCategoryID, 
				DD.AssetID, 
				DD.StockBatchID, 
				DD.HandlingFeePerc
			FROM #DetailTable DD 
			LEFT JOIN #MasterTable MT
				ON DD.DocID = MT.DocID 
				AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0)
			LEFT JOIN (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock) STK
				ON DD.StockID = STK.StockID 
			LEFT JOIN @NewIDs N
				ON MT.TempDocID  = N.IDTemp 
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.TempDocID is NOT NULL
		END

		IF @NewDocumentType in ('Quote','Cost Estimate') 
		BEGIN 
			--Create new Master Doc 
			INSERT INTO COST_ESTIMATE_MASTER
			(
				CreatedBy, DateCreated, DateCompleted, EntityID, DocStatus, Memo, SalesRepID, LastUpdated, ProjectID, DivisionID, 
				Currency, ROE, TaxTypeID, Tax, AttentionOf, ClientPo, PreviousDocID, [Delivery], [Courier], [Address], [City],
				[Region], [Country], [Code]
			)       
			OUTPUT INSERTED.[DocID], @CurrentDocID  
				INTO @NewIDs
			SELECT  
				MT.CreatedBy, 
				GETDATE(), 
				DATEADD(month, ISNULL(MT.FutureDated,0), 
				MT.DateCreated), 
				MT.EntityID, 
				'Open', 
				MT.Notes, 
				MT.CreatedBy,
				GETDATE(),
				MT.ProjectID, 
				MT.DivisionID, 
				MT.Currency, 
				MT.ROE, 
				MT.TaxTypeID, 
				MT.Tax, 
				MT.EntityContactID, 
				MT.BasedOnValue,
				CASE WHEN @TriggerDocument in ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
					THEN MT.DocID 
					ELSE Null 
					END AS [PreviousDocID],
				MT.[Delivery], 
				MT.[Courier], 
				MT.[Address], 
				MT.[City], 
				MT.[Region], 
				MT.[Country],
				MT.[Code]
			FROM #MasterTable MT 
			LEFT JOIN 
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID,  
					DivisionID, 
					ClientPO 
				FROM DEBTOR_MASTER 
				WHERE DocType = @NewDocumentType
				AND DocStatus IN('Open') 
				GROUP BY  EntityID, DivisionID,ClientPO) DM
				ON MT.EntityID = DM.EntityID
				AND MT.DivisionID = DM.DivisionID 
				AND ISNULL(MT.BasedOnValue,'') LIKE ISNULL(DM.ClientPO, '') COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
			AND CASE 
					WHEN ISNULL(MT.AddToExisting,0) = 0 
					THEN 0 
					ELSE CASE WHEN ISNULL(MT.AddToExisting,0) = 1 AND ISNULL(DM.DocID,0) = 0 THEN 0 ELSE 1 END END = 0 

			--Get the existing Master doc
			INSERT INTO @NewIDs 
			(
					IDNew, IDTemp
			)
			SELECT 
				DM.DocID, 
				@CurrentDocID
			FROM #MasterTable MT 
			LEFT JOIN
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID, 
					DivisionID, 
					ClientPO 
				FROM COST_ESTIMATE_MASTER 
				WHERE DocStatus IN ('Open')  
				GROUP BY 
					EntityID, 
					DivisionID,
					ClientPO
			) DM
				ON MT.EntityID = DM.EntityID
				AND MT.DivisionID = DM.DivisionID 
				AND MT.BasedOnValue LIKE DM.ClientPO COLLATE Database_Default
			WHERE MT.TempDocID = @CurrentDocID
				AND MT.AddToExisting = 1
				AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)
									
			--Create Doc Details
			INSERT INTO COST_ESTIMATE_DETAIL
			(
				DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, DiscPerc, TaxTypeID, Tax, 
				IsMArginBased, MarkupPerc, WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID, ClientID, 
				ProjectID, DivisionID, ReportCategoryID, AssetID, StockBatchID, HandlingFeePerc
			)  
			SELECT 
				N.IDNew AS [NewID], 
				DD.StockID, 
				DD.StockCode, 
				DD.StockDescription, 
				DD.Qty, 
				DD.PriceCategoryID, 
				DD.CostPriceEx, 
				DD.PriceEx, 
				DD.DiscPerc, 
				DD.TaxTypeID, 
				DD.Tax, 
				DD.IsMArginBased, 
				DD.MarkupPerc, 
				DD.WastePerc, 
				DD.Comments, 
				DD.ContainerID, 
				DD.GroupName, 
				null AS [ComponentOfLineID], 
				DD.[Rank], 
				CASE WHEN DD.SupplierID = 0 THEN null ELSE DD.SupplierID END, 
				DD.EntityID, 
				DD.ProjectID, 
				DD.DivisionID, 
				DD.ReportCategoryID, 
				DD.AssetID, 
				DD.StockBatchID, 
				DD.HandlingFeePerc
			FROM #DetailTable DD 
			LEFT JOIN #MasterTable MT
				ON DD.DocID = MT.DocID  AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0 )
			LEFT JOIN @NewIDs N
				ON MT.TempDocID   = N.IDTemp 
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.TempDocID is NOT NULL

		END

		IF @NewDocumentType in ('Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer') 
		BEGIN  
			INSERT INTO EXPENDITURE_MASTER
			(
				CreatedBy, DateCreated,DateCompleted,LastUpdated, DocType, DocStatus, ClientPO, Memo, PreviousDocID, ClientID,
				SupplierID, StockID,StockCode, StockDescription, Currency, ROE, Qty, TaxTypeID, Tax, DivisionID, ProjectID, PODocID,
				Comments, ActualClaimDate, SupplierName
			)
			OUTPUT INSERTED.[DocID], @CurrentDocID 
			INTO @NewIDs
			SELECT  
				MT.CreatedBy, 
				GETDATE(),
				DATEADD(month, 
				ISNULL(MT.FutureDated,0), 
				MT.DateCreated), 
				GETDATE(), 
				@NewDocumentType, 
				'Open',
				MT.BasedOnValue, 
				MT.Notes, 
				CASE --PreviousDocID
					WHEN @TriggerDocument IN ('Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer') 
					THEN MT.DocID 
					ELSE null END,
				MT.EntityID, 
				MT.SupplierEntityID, 
				DT.StockID, 
				DT.StockCode, 
				DT.StockDescription, 
				MT.Currency, 
				MT.ROE, 
				DT.Qty, 
				MT.TaxTypeID, 
				MT.Tax,
				MT.DivisionID, 
				MT.ProjectID, 
				CASE 
					WHEN @TriggerDocument IN ('Purchase Order') 
					THEN MT.DocID 
					ELSE NULL END AS [PODocID], 
				DT.Comments,
				MT.DateCreated, 
				(SELECT Top 1 Company FROM Entity WHERE Entityid = MT.SupplierEntityID)
			FROM #MasterTable MT 
			LEFT JOIN #DetailTable DT
				ON DT.DocID = MT.DocID  AND (DT.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0 )
			WHERE MT.TempDocID = @CurrentDocID

			-- No line item details so no need to import from #DetailsTable

		END

		IF @NewDocumentType in ('Multi-Billing') 
		BEGIN  
			INSERT INTO BILLING_MASTER
			(
				CreatedBy, DateCreated, DateCompleted, EntityID, DocType, DocStatus, PreviousDocID, SalesRepID, ClientPO, other4, 
				other5, other6,	LastUpdated, ProjectID, DivisionID, Currency, Roe, TaxTypeID, Tax, AttentionOf, NeverExpire, StartDate, 
				EndDate, OCInterval, IsCreditor, Descr
			)
			OUTPUT INSERTED.[DocID], @CurrentDocID  
			INTO @NewIDs
			SELECT  
				MT.CreatedBy, 
				GETDATE(), 
				MT.DateCreated,
				CASE --EntityID
					WHEN @NewDocumentType IN ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
					THEN MT.SupplierEntityID 
					ELSE MT.EntityID 
				END,
				CASE --DocType
					WHEN @NewDocumentType IN ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
					THEN 'Supplier Invoice' 
					ELSE 'Invoice' 
				END,
				'Active', 
				MT.DocID, 
				MT.CreatedBy, 
				MT.Ref, 
				MT.Other4, 
				MT.Other5, 
				MT.Other6, 
				GETDATE(), 
				MT.ProjectID, 
				MT.DivisionID, 
				MT.Currency, 
				MT.ROE, 
				MT.TaxTypeID, 
				MT.Tax, 
				CASE 
					WHEN @NewDocumentType IN ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
					THEN MT.SupplierEntityContactID 
					ELSE EntityContactID 
				END,
				1 AS [NeverExpire], 
				DATEADD(month, ISNULL(MT.FutureDated,0), MT.DateCreated) AS [StartDate],
				DATEADD(month, ISNULL(MT.FutureDated,0) + 12, MT.DateCreated) AS [EndDate], 
				'Monthly', 
				CASE 
					WHEN @NewDocumentType in ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
					THEN 1 
					ELSE 0 
				END,
				MT.BasedOnValue 
			FROM #MasterTable MT 
			LEFT JOIN 
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID, 
					ProjectID, 
					DivisionID, 
					ClientPO 
					FROM BILLING_MASTER 
					WHERE DocStatus = 'Active' 
					GROUP BY  
						EntityID, 
						ProjectID,
						DivisionID,
						ClientPO
			) DM
				ON MT.EntityID = DM.EntityID AND MT.DivisionID = DM.DivisionID 
				/*AND ISNULL(MT.BasedOnValue,'') LIKE ISNULL(DM.Descr,'')  COLLATE database_default*/
			WHERE MT.TempDocID = @CurrentDocID
			AND 
			CASE WHEN 
				ISNULL(MT.AddToExisting,0) = 0 
			THEN 0 
			ELSE CASE WHEN 
				ISNULL(MT.AddToExisting,0) = 1 AND ISNULL(DM.DocID,0) = 0 
			THEN 0 
			ELSE 1 END 
			END = 0 

			--Get the existing Master doc
			INSERT INTO @NewIDs 
			(
				IDNew, IDTemp
			)
			SELECT 
				DM.DocID, 
				@CurrentDocID
			FROM #MasterTable MT 
			LEFT JOIN 
			(
				SELECT 
					MAX(DocID) AS [DocID], 
					EntityID,  
					DivisionID 
					/*, Descr*/  
				FROM BILLING_MASTER 
				WHERE DocStatus IN ( 'Active') 
				GROUP BY 
					EntityID, 
					DivisionID 
					/*,Descr*/
			) DM
			ON MT.EntityID = DM.EntityID --  AND MT.DivisionID = DM.DivisionID /*AND MT.BasedOnValue LIKE DM.Descr COLLATE Database_Default*/
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.AddToExisting = 1
			AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)

				
			--Create Doc Details
			INSERT INTO BILLING_DETAIL
			(
				DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, DiscPerc, TaxTypeID, 
				Tax, IsMArginBased, MarkupPerc,	WastePerc, Comments, ContainerID, GroupName, [Rank], SupplierID, ClientID, 
				ProjectID, DivisionID, ReportCategoryID, AssetID, StockBatchID, HandlingFeePerc
			)   
			SELECT 
				N.IDNew AS [NewID], 
				DD.StockID, 
				DD.StockCode, 
				DD.StockDescription,
				DD.Qty, 
				DD.PriceCategoryID, 
				DD.CostPriceEx, 
				DD.PriceEx, 
				DD.DiscPerc, 
				DD.TaxTypeID, 
				DD.Tax, 
				DD.IsMarginBased, 
				DD.MarkupPerc,
				DD.WastePerc, 
				DD.Comments, 
				DD.ContainerID, 
				DD.GroupName,  
				DD.[Rank], 
				DD.SupplierID, 
				DD.EntityID, 
				DD.ProjectID, 
				DD.DivisionID, 
				DD.ReportCategoryID, 
				CASE 
				WHEN DD.AssetID = 0 
				THEN null 
				ELSE DD.AssetID END, 
				DD.StockBatchID, 
				DD.HandlingFeePerc
			FROM #DetailTable DD 
			LEFT JOIN #MasterTable MT
				ON DD.DocID = MT.DocID AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0 )
			LEFT JOIN @NewIDs N
				ON MT.TempDocID = N.IDTemp 
			WHERE MT.TempDocID = @CurrentDocID
			AND MT.TempDocID IS NOT NULL
			END


			IF @NewDocumentType IN ('Job') 
			BEGIN  
				INSERT INTO Projects
				(
					EntityID, EntityContactID, ProjectName, DateStart, DateEnd, ProjectNotes, DATEADDed, IsComplete, isJob, ClientPo, 
					DivID, CEDocID, DateModified, ModifiedBy, ProjectNum, CreatedBy, BillingStatusID, ProjectStateID, FromDoc, FromDocID
				)
				OUTPUT INSERTED.[ProjectID], @CurrentDocID   
				INTO @NewIDs
				SELECT  
					MT.EntityID, 
					MT.EntityContactID, 
					MT.BasedOnValue, 
					convert(Varchar,DATEADD(month, ISNULL(MT.FutureDated,0),
					MT.DateCreated),111) AS [DateStart], 
					convert(Varchar,DATEADD(HOUR, ISNULL(MT.FutureDated,0) + 1 , MT.DateCreated),111) AS [DateEnd], 
					MT.Notes, 
					GETDATE() AS DATEADDed, 
					0 AS IsComplete, 
					1 AS [Is Job],
					MT.Ref, 
					MT.DivisionID, 
					CASE WHEN @TriggerDocument in('Cost Estimate', 'Quote')  THEN MT.DocID ELSE Null END, 
					GETDATE(), 
					@CreatedBy,
					MT.BasedOnValue, 
					@CreatedBy, 
					0,
					(	--ProjectstateID
						SELECT MIN(LookupID) 
						FROM Lookup 
						WHERE class LIKE 'ProjectState' 
						and (Isdefault =1 OR (ltrim(rtrim(value)) LIKE 'New' 
						OR ltrim(rtrim(value)) LIKE 'Open' ))
					), 
					@TriggerDocument,
					MT.DocID
				FROM #MasterTable MT 
				LEFT JOIN ( SELECT MAX(ProjectID) AS [DocID], EntityID,  DivID, ProjectName 
							FROM Projects 
							WHERE ISNULL(IsComplete,0) =0 and ISNULL(isjob,0) = 1  
							GROUP BY  EntityID, DivID,ProjectName) DM
				ON MT.EntityID = DM.EntityID AND MT.DivisionID = DM.DivID AND MT.BasedOnValue LIKE DM.ProjectName COLLATE Database_Default
				WHERE MT.TempDocID = @CurrentDocID
				AND CASE WHEN 
					ISNULL(MT.AddToExisting,0) = 0 THEN 0 
				ELSE CASE WHEN 
					ISNULL(MT.AddToExisting,0) = 1 AND ISNULL(DM.DocID,0) = 0 THEN 0 ELSE 1 END END = 0 

				--Get the existing Master doc
				INSERT INTO @NewIDs
				(
					IDNew, IDTemp
				)
				SELECT 
					DM.DocID, 
					@CurrentDocID
				FROM #MasterTable MT 
				LEFT JOIN 
				(
					SELECT 
						MAX(ProjectID) AS [DocID], 
						EntityID,  
						DivID AS [DivisionID], 
						ProjectNum AS [ClientPo] 
					FROM Projects 
					WHERE isJob =1 
					AND ISNULL(IsComplete,0) = 0 
					GROUP BY 
						EntityID, 
						DivID, 
						ProjectNum
				) DM
				ON MT.EntityID = DM.EntityID 
				AND MT.DivisionID = DM.DivisionID 
				AND MT.BasedOnValue LIKE DM.ClientPO COLLATE Database_Default
				WHERE MT.TempDocID = @CurrentDocID
				AND MT.AddToExisting = 1
				AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)
				

				
				--Create Doc Details
				INSERT INTO Job_Stock 
				(
					DocID, StockID, StockCode, StockDescription, Qty, PriceCategoryID, CostPriceEx, PriceEx, DiscPerc, TaxTypeID, 
					Tax,IsMArginBased, MarkupPerc,	WastePerc, Comments, ContainerID, GroupName, ComponentOfLineID, [Rank], SupplierID, 
					ClientID, ProjectID, DivisionID, ReportCategoryID, AssetID, StockBatchID 
				)     
				SELECT 
					N.IDNew AS [NewID], 
					DD.StockID, 
					DD.StockCode, 
					DD.StockDescription, 
					DD.Qty, 
					DD.PriceCategoryID,
					DD.CostPriceEx, 
					DD.PriceEx, 
					DD.DiscPerc, 
					DD.TaxTypeID, 
					DD.Tax, 
					DD.IsMArginBased, 
					DD.MarkupPerc,
					DD.WastePerc, 
					DD.Comments, 
					DD.ContainerID, 
					DD.GroupName, 
					NULL AS [ComponentOfLineID], 
					DD.[Rank], 
					DD.SupplierID, 
					DD.EntityID, 
					N.IDNew, 
					DD.DivisionID, 
					DD.ReportCategoryID,
					DD.AssetID, 
					DD.StockBatchID
				FROM #DetailTable DD 
				LEFT JOIN #MasterTable MT
					ON DD.DocID = MT.DocID 
					AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0 )
				LEFT JOIN @NewIDs N
					ON MT.TempDocID  = N.IDTemp 
				WHERE MT.TempDocID = @CurrentDocID
				AND MT.TempDocID IS NOT NULL
			END

			IF @NewDocumentType IN ('Project') 
			BEGIN  
				INSERT INTO Projects
				(
					EntityID, EntityContactID, ProjectName, DateStart,DateEnd, ProjectNotes, DATEADDed,IsComplete, isJob, ClientPo, 
					DivID, CEDocID, DateModified, ModifiedBy, ProjectNum, CreatedBy, BillingStatusID, ProjectStateID
				)
				OUTPUT INSERTED.[ProjectID], @CurrentDocID   
				INTO @NewIDs
				SELECT 
					MT.EntityID, 
					MT.EntityContactID, 
					MT.BasedOnValue, 
					CONVERT(varchar, DATEADD(MONTH, ISNULL(MT.FutureDated,0), MT.DateCreated), 111) AS [DateStart], 
					CONVERT(Varchar, DATEADD(MONTH, ISNULL(MT.FutureDated,0), MT.DateCreated), 111) AS [DateEnd], 
					MT.Notes, 
					GETDATE(), 
					0 , 
					0 AS [Is Job],
					MT.Ref, 
					MT.DivisionID, 
					CASE WHEN @TriggerDocument in('Cost Estimate', 'Quote') THEN MT.DocID ELSE NULL END, 
					GETDATE(), 
					@CreatedBy,
					MT.BasedOnValue, 
					@CreatedBy, 
					0,
					(--ProjectState
						SELECT 
							MIN(LookupID) 
						FROM Lookup 
						WHERE Class LIKE 'ProjectState' 
						AND (LTRIM(RTRIM([Value])) LIKE 'New' OR LTRIM(RTRIM([Value])) LIKE 'Open')
					)
				FROM #MasterTable MT 
				LEFT JOIN 
				(
					SELECT 
						MAX(ProjectID) AS [DocID], 
						EntityID, 
						DivID, 
						ProjectName 
					FROM Projects 
					WHERE ISNULL(IsComplete,0) = 0 
					AND ISNULL(isJob, 0) = 0  
					GROUP BY 
						EntityID, 
						DivID,
						ProjectName
				) DM
				ON MT.EntityID = DM.EntityID 
				AND MT.DivisionID = DM.DivID 
				AND MT.BasedOnValue LIKE DM.ProjectName 
				COLLATE Database_Default
				WHERE MT.TempDocID = @CurrentDocID
				AND CASE 
						WHEN ISNULL(MT.AddToExisting,0) = 0 
						THEN 0 
						ELSE CASE 
						WHEN ISNULL(MT.AddToExisting,0) = 1 AND ISNULL(DM.DocID,0) = 0 
						THEN 0 
						ELSE 1 END 
					END = 0 

				--Get the existing Master doc
				INSERT INTO @NewIDs 
				(
					IDNew, IDTemp
				)
				SELECT 
					DM.DocID, 
					@CurrentDocID
				FROM #MasterTable MT 
				LEFT JOIN 
				(
					SELECT 
						MAX(ProjectID) AS [DocID], 
						EntityID, 
						DivID AS [DivisionID], 
						ClientPO 
					FROM Projects 
					WHERE ISNULL(isJob, 0) = 0 
					AND ISNULL(IsComplete,0) = 0  
					GROUP BY 
						EntityID, 
						DivID,
						ClientPO
				) DM
				ON MT.EntityID = DM.EntityID 
				AND MT.DivisionID = DM.DivisionID 
				AND MT.BasedOnValue LIKE DM.ClientPO 
				COLLATE Database_Default
				WHERE MT.TempDocID = @CurrentDocID
				AND MT.AddToExisting = 1
				AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)
				
				--Create Doc Details
				INSERT INTO Modules 
				(
					ProjectID, ModuleName, EstHours, ModuleNotes, EntityID, StartDate, EndDate, CurrentRate, Progress, StockID, 
					IsActive, PriceCategoryID
				)  
				SELECT 
					N.IDNew AS [NewID], 
					DD.StockDescription, 
					DD.Qty,
					DD.Comments, 
					MT.EntityID,  
					CONVERT(varchar, GETDATE(), 111), 
					CONVERT(varchar, DATEADD(YEAR,1,GETDATE()), 111),
					DD.PriceEx, 
					0, 
					DD.StockID, 
					1, 
					DD.PriceCategoryID
				FROM #DetailTable DD 
				LEFT JOIN #MasterTable MT
					ON DD.DocID = MT.DocID 
					AND (DD.LineID = MT.LineID OR ISNULL(MT.LineID,0) = 0)
				LEFT JOIN @NewIDs N
					ON MT.TempDocID = N.IDTemp 
				WHERE MT.TempDocID = @CurrentDocID
				AND MT.TempDocID IS NOT NULL
			END

			IF @NewDocumentType IN ('Ticket') 
			BEGIN  
				INSERT INTO Tickets
				(
					UserID, EntityID, tSubj, tMessage, ProjectID, tStatus, ContactID, DateCaptured, LogByID, TicketType, 
					ReMINderDateTime, DateCompleted,DivID, ClientPO, CEDocID, Reference, DispatchDate, isComplete, SupplierID, 
					LastModifiedBy, LastModifiedDate, TicketManagerID, FromDoc, FromDocID
				)
				OUTPUT INSERTED.[TicketID], @CurrentDocID 
				INTO @NewIDs
				SELECT 
					TM.UserID, 
					ISNULL(MT.EntityID, MT.SupplierEntityID), 
					MT.Ref, 
					MT.Notes, 
					MT.ProjectID,  
					TS.LookupID, 
					MT.EntityContactID, 
					GETDATE(), 
					@CreatedBy,
					TT.LookupID, 
					MT. DateCreated, 
					GETDATE(), 
					MT.DivisionID, 
					MT.Ref, 
					NULL, 
					MT.Ref, 
					NULL, 
					0 AS [IsComplete], 
					MT.SupplierEntityID, 
					@CreatedBy,  
					GETDATE(), 
					TM.UserID, 
					@TriggerDocument, 
					MT.DocID
				FROM #MasterTable MT 
				LEFT JOIN (SELECT TOP 1 * FROM Lookup WHERE class = 'TicketStatus' AND IsDefault = 1) TS
					ON TS.IsDefault = 1
				LEFT JOIN (SELECT TOP 1 *  FROM Lookup WHERE class = 'TicketType' AND IsDefault = 1) TT
					ON TT.IsDefault = 1
				LEFT JOIN 
				(	
					SELECT 
						MAX(U.USerID) AS [UserID], 
						S.Departmentid AS [DivID]
					FROM USERS U 
					LEFT JOIN (SELECT StaffID, IsTicketManager, Departmentid FROM  Staff) S 
						ON U.StaffID = S.StaffID 
					WHERE ISNULL(S.isTicketManager,0)  = 1
					GROUP BY S.Departmentid
				) TM
					ON TM.DivID = MT.DivisionID 
				WHERE MT.TempDocID = @CurrentDocID

				-- No line item details so no need to import from #DetailsTable
			END
			
			IF @NewDocumentType IN ('Action') 
			BEGIN  
				INSERT INTO Activity
				(
					AddedByID, Divid, DATEADDed, EntitycontactID,Comments,DateAction, DateNextAction, UserID, EntityID, isComplete, ProjectID
				)
				OUTPUT INSERTED.[ActivityID], @CurrentDocID 
				INTO @NewIDs
				SELECT  
					MT.CreatedBy,
					MT.DivisionID, 
					MT.DateCreated, 
					MT.EntityContactID, 
					ISNULL(MT.BasedOnValue, MT.Notes), 
					DATEADD(MONTH, 
					ISNULL(MT.FutureDated, 0), MT.DateCreated), 
					DATEADD(MONTH, ISNULL(MT.FutureDated, 0), MT.DateCreated),
					MT.SalesRepID,
					MT.EntityID, 
					0, 
					MT.ProjectID 
				FROM #MasterTable MT 
				WHERE MT.TempDocID = @CurrentDocID

				-- No line item details so no need to import from #DetailsTable
			END


			IF @NewDocumentType IN ('Opportunity') 
			BEGIN  
				INSERT INTO Opportunities
				(
					EntityID, DivisionID, SalesConsID,Product, Qty, CostPrice,SellingPrice, Notes
				)
				OUTPUT INSERTED.[OpportunityID], @CurrentDocID
				INTO @NewIDs
				SELECT 
					MT.EntityID, 
					MT.DivisionID,
					MT.SalesRepID, 
					ISNULL(MT.BasedOnValue, MT.Ref), 
					1, 
					0,
					0,
					MT.Notes
				FROM #MasterTable MT 
				WHERE MT.TempDocID = @CurrentDocID
				
				--Get the existing Master doc
				INSERT INTO @NewIDs
				(
					IDNew, IDTemp
				)
				SELECT 
					DM.DocID, 
					@CurrentDocID
				FROM #MasterTable MT 
				LEFT JOIN 
				(
					SELECT 
						MAX([OpportunityID]) AS [DocID], 
						EntityID, 
						DivisionID 
					FROM Opportunities 
					GROUP BY 
						EntityID, 
						DivisionID
				) DM
					ON MT.EntityID = DM.EntityID 
					AND MT.DivisionID = DM.DivisionID 
				WHERE MT.TempDocID = @CurrentDocID
				AND MT.AddToExisting = 1
				AND @CurrentDocID NOT IN (SELECT IDTemp FROM @NewIDs)

				INSERT INTO OpportunitiesContacts
				(
					OpportunityID, 
					ContactID
				)
				SELECT
					N.IDNew, 
					MT.EntityContactID 
				FROM #MasterTable MT 
				LEFT JOIN @NewIDs N
					ON MT.TempDocID = N.IDTemp 
				WHERE MT.TempDocID = @CurrentDocID

				-- No line item details so no need to import from #DetailsTable
			END

			IF @NewDocumentType in ('Call Log') 
			BEGIN  
				INSERT INTO CallLog
				(
					CallCreatorID, CallDate, EntityContactID, DivID, UserID, CallDescription, Notes, CallSubject, AdvCall, isComplete,
					EndDate, [Date], ProjectID
				)
				OUTPUT INSERTED.[CallLogID], @CurrentDocID 
				INTO @NewIDs
				SELECT  
					MT.CreatedBy, 
					DATEADD(MONTH, ISNULL(MT.FutureDated, 0), MT.DateCreated), 
					MT.EntityContactID, 
					MT.DivisionID, 
					MT.SalesRepID, 
					MT.Notes, 
					NULL, 
					ISNULL(MT.BasedOnValue, MT.Ref), 
					1, 
					0, 
					DATEADD(MONTH, ISNULL(MT.FutureDated,0), MT.DateCreated),
					DATEADD(month, ISNULL(MT.FutureDated,0), MT.DateCreated), 
					MT.ProjectID  
				FROM #MasterTable MT 
				WHERE MT.TempDocID = @CurrentDocID
				-- No line item details so no need to import from #DetailsTable
			END



			/*******************************************************************************************************       
			Update the original document.
			*******************************************************************************************************/
			
			SET @NewPKID = 
			(
				SELECT TOP 1 
					N.IDNew 
				FROM #MasterTable MT 
				LEFT JOIN @NewIDs N	
					ON MT.TempDocID  = N.IDTemp 
				WHERE MT.TempDocID = @CurrentDocID 
			)

			IF @TriggerDocument IN ('Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer') 
			BEGIN 
				UPDATE EXPENDITURE_MASTER 
				SET 
					AssetID = @NewPKID
				WHERE DocID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
				AND @NewDocumentType in ('Asset')

				UPDATE EXPENDITURE_MASTER 
				SET 
					ProjectID = @NewPKID 
				WHERE DocID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID
				) 
				AND @NewDocumentType IN ('Project','Job')
			END

			IF @TriggerDocument IN ('Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note') 
			BEGIN 
				UPDATE DEBTOR_DETAIL 
				SET 
					AssetID = @NewPKID 
				WHERE LineID IN
				(
					SELECT LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
				AND @NewDocumentType IN ('Asset')
				UPDATE DEBTOR_DETAIL 
				SET 
					ProjectID = @NewPKID 
				WHERE LineID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID
				) 
					AND @NewDocumentType IN ('Project','Job')

			END

			IF @TriggerDocument IN ('Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note') 
			BEGIN 
				UPDATE CREDITOR_DETAIL 
				SET 
					AssetID = @NewPKID 
					WHERE LineID IN 
					(
						SELECT 
							LineID 
						FROM #MasterTable 
						WHERE TempDocID = @CurrentDocID 
					) 
					AND @NewDocumentType IN ('Asset')
				UPDATE CREDITOR_DETAIL 
				SET 
					ProjectID = @NewPKID 
				WHERE LineID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
				AND @NewDocumentType IN ('Project','Job')
			END

			IF @TriggerDocument IN ('Quote', 'Cost Esitmate Detail', 'B2BSales') 
			BEGIN 
				UPDATE COST_ESTIMATE_DETAIL 
				SET 
					AssetID = @NewPKID 
				WHERE LineID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
				AND @NewDocumentType IN ('Asset')

				UPDATE COST_ESTIMATE_DETAIL 
				SET 
					ProjectID = @NewPKID 
				WHERE LineID IN 
				(
					SELECT 
						LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
					AND @NewDocumentType in ('Project', 'Job')
			END

			IF @TriggerDocument in ('Project', 'Job') 
			BEGIN 
				UPDATE JOB_Stock 
				SET 
					AssetID = @NewPKID 
				WHERE LineID IN 
				(
					SELECT LineID 
					FROM #MasterTable 
					WHERE TempDocID = @CurrentDocID 
				) 
				AND @NewDocumentType in ('Asset')
			END

			INSERT INTO ProjectAsset 
			(
				ProjectID, 
				AssetID
			)

			SELECT DISTINCT	
				JS.ProjectID,
				JS.AssetID
			FROM Job_Stock JS
			WHERE ISNULL(JS.AssetID, 0) > 0
			AND ISNULL(JS.ProjectID, 0) > 0
			AND NOT EXISTS 
			(
				SELECT 
					* 
				FROM ProjectAsset 
				WHERE ProjectID = JS.ProjectID 
				AND AssetID = JS.AssetID
			)

			/*******************************************************************************************************       
			Move to the next document
			*******************************************************************************************************/      
			INSERT INTO DocumentFlowLog 
			(
				TriggerDocument, TriggerDocID, TriggerDocStatus, TriggerDate, TriggerUserID, NewDocument, NewDocID
			)
			SELECT 
				@TriggerDocument, 
				@TriggerDocID, 
				@TriggerStatus, 
				GETDATE(), 
				@CreatedBy,  
				@NewDocumentType, 
				@NewPKID 
			

			SET @CurrentDocID = 
			(
				SELECT 
					MIN(TempDocID) 
				FROM #MasterTable 
				WHERE TempDocID IS NOT NULL 
				AND TempDocID > @CurrentDocID
			) 
		END

	/*******************************************************************************************************       
	Move to the next template
	*******************************************************************************************************/
	SET @DocumentFlowID = 
	(
		SELECT 
			MIN(DocumentFlowID) 
		FROM DocumentFlow 
		WHERE TriggerDocument LIKE @TriggerDocument 
		AND TriggerStatus LIKE @TriggerStatus 
		AND DocumentFlowID > @DocumentFlowID
	)
	

END

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO