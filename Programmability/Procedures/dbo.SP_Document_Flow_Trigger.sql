SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Document_Flow_Trigger]
(
    @TriggerDocument varchar(255),
    @TriggerDocID Bigint,
    @TriggerStatus varchar(100),
    @CreatedBy int
)
AS


--Created by		:      Hal Fynn
--Created date      :      2016/09/20 14:58 
--Modified by		:      Hemendra Vanpariya
--Last modified     :      2025/04/07
--Comment			:	   TicketID not saved in Job so i have  added field

/*
--SP Test Params
DECLARE @TriggerDocument as varchar(255)
DECLARE @TriggerDocID as Bigint
DECLARE @TriggerStatus as varchar(50)
DECLARE @CreatedBy as int
SET @TriggerDocument=  'Job'
SET @TriggerStatus= 'Complete'
SET @CreatedBy = 1
SET @TriggerDocID =  791 --1806 --76562
*/


--SET ANSI_WARNINGS OFF
SET NOCOUNT ON

--Internal params
DECLARE @DocumentFlowID as int
DECLARE @NewDocumentType as varchar(255)
DECLARE @SSQL as varchar(8000)
DECLARE @Where as varchar(8000)
DECLARE @i as int
DECLARE @CurrentDocID as bigint
DECLARE @NewPKID as bigint
DECLARE @DivID as bigint


SET @TriggerStatus = LTRIM(RTRIM(@TriggerStatus))
DECLARE @LeadEnableSalesboard varchar(50) = (select TOP 1 SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD_LEAD')
DECLARE @DealEnableSalesboard varchar(50) = (select TOP 1 SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD')

--For the returned IDs of newly created records
DECLARE @NewIDs as Table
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
    TempDocID int IDENTITY(1, 1),
    DocID Bigint,
    DocNo int,
    DocType varchar(255),
    DocStatus varchar(50),
    CreatedBy Int,
    SalesRepID int,
    DateCreated DateTime,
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
    [City] varchar(8000),
    [Region] varchar(8000),
    [Country] varchar(8000),
    [Code] varchar(8000),
    [DeliveryDate] Datetime,
	LeadID int,
	TicketID int,
	QuoteID int
)



--Detail Table is pouplated with the triggering doc's line info, then used to insert.
IF OBJECT_ID(N'tempdb..#DetailTable', N'U') IS NOT NULL
BEGIN
    DROP TABLE #DetailTable
END
CREATE TABLE #DetailTable
(
    TempLineID int IDENTITY(1, 1),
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
    ETADate datetime null,
	LeadID int,
	TicketID int,
	QuoteID int
)
--Conditions table used for selection criteria
DECLARE @ConditionsTable TABLE
(
    ID int IDENTITY(1, 1),
    FieldName varchar(50),
    Criteria varchar(5),
    Condition varchar(255),
    Operrand varchar(5)
)

--Triggers the document creation one by one (in case there are multiple rules for a single document)
SET @DocumentFlowID =
(
    SELECT Min(DF.DocumentFlowID)
    FROM DocumentFlow DF
        LEFT JOIN (SELECT * FROM DocumentFlowLog where TriggerDocID = @TriggerDocID) DFL
            ON DF.TriggerDocument = DFL.TriggerDocument
               AND DF.TriggerStatus = DFL.TriggerDocStatus
			   AND ISNULL(DF.Duplicate,0) = 0
    WHERE ISNULL(DF.IsActive,0) = 1 AND DF.TriggerDocument like @TriggerDocument
          AND DF.TriggerStatus like @TriggerStatus
          AND DFL.DocumentFlowLogID is Null /*To prevent duplicates in the event of a document being reopened and recompleted*/
)


WHILE @DocumentFlowID is not null
BEGIN

    DELETE FROM #MasterTable
    DELETE FROM #DetailTable
    DELETE FROM @ConditionsTable
    DELETE FROM @NewIDs
    SET @DivID =
    (
        SELECT isnull(DivisionID, 0)
        FROM DocumentFlow
        where DocumentFlowID = @DocumentFlowID
    )

    /*******************************************************************************************************      
Get the conditions for this  trigger, and form a "where" clause from them:
*******************************************************************************************************/
    SET @Where = ''
    SET @i = 1
    INSERT INTO @ConditionsTable
    (
        FieldName,
        Criteria,
        Condition,
        Operrand
    )
    SELECT FieldName,
           Criteria,
           Condition,
           Operrand
    FROM DocumentFlowCondition
    WHERE DocumentFlowID = @DocumentFlowID

    WHILE @i <= (SELECT MAX(ID) FROM @ConditionsTable)
    BEGIN
        SET @Where
            = isnull(@Where, '')
              + isnull(
                (
                    SELECT ' (convert(varchar,[' + FieldName + '])  ' + Criteria + ' ''' + ltrim(rtrim(Condition))
                           + ''' ) ' + Operrand
                    FROM @ConditionsTable
                    WHERE ID = @i
                ),
                ''
                      )
        SET @i = @i + 1
    END
    IF @Where <> ''
    BEGIN
        SET @Where =
        (
            SELECT ' WHERE ' + left(@where, LEN(@Where) - 4)
        )
    END



    /*******************************************************************************************************      
Get the trigger documents details and put it into a generic Master table:
*******************************************************************************************************/

    IF @TriggerDocument in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            AddToExisting,
            BasedOnField,
            FutureDated,
            [Delivery],
            [Courier],
            [Address],
            [City],
            [Region],
            [Country],
            [Code]
        )
        SELECT DM.DocID,
               DM.DocNo,
               DM.DocType,
               DM.DocStatus,
               @CreatedBy as [CreatedBy],
               DM.SalesRepID as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               DM.Memo as [Notes],
               ISNULL(DM.ClientPo, '') as [Ref],
               DM.other4,
               DM.other5,
               DM.other6,
               DM.EntityID,
               DM.AttentionOf as [EntityContactID],
               ES.EntityID,
               ES.InvoiceTo,
               DM.ProjectID,
               DM.DivisionID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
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
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON DM.DocType like DF.TriggerDocument
                   AND DM.DocStatus = DF.TriggerStatus
            LEFT JOIN
            (SELECT DocID, LineID, SupplierID FROM DEBTOR_DETAIL) DD
                ON DM.DocID = DD.DocID
                   AND DF.ForEach = 'Line Item'
            LEFT JOIN
            (SELECT EntityID, Company, InvoiceTO FROM Entity) ES
                ON DD.SupplierID = ES.EntityID
        WHERE DM.DocID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

    IF @TriggerDocument in ( 'Quote', 'Cost Estimate', 'B2BSales' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated,
            [Delivery],
            [Courier],
            [Address],
            [City],
            [Region],
            [Country],
            [Code],
            [DeliveryDate],
			[QuoteID]
        )
        SELECT DM.DocID,
               DM.DocID,
               @TriggerDocument as [DocType],
               DM.DocStatus,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               DM.Memo as [Notes],
               ISNULL(DM.ClientPo, '') as [Ref],
               DM.accCostOther4 as [Other4],
               DM.accCostOther5 as [Other5],
               DM.accCostOther6 as [Other6],
               DM.EntityID,
               DM.AttentionOf as [EntityContactID],
               ES.EntityID,
               ES.InvoiceTo,
               DM.ProjectID,
               DM.DivisionID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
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
               DM.DeliveryDate,
			   DM.DocID
        FROM COST_ESTIMATE_MASTER DM
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument like DF.TriggerDocument
                   AND DM.DocStatus = DF.TriggerStatus
            LEFT JOIN
            (
                SELECT DocID,
                       LineID,
                       SupplierId,
                       ComponentOfLineID
                FROM COST_ESTIMATE_DETAIL
            ) DD
                ON DM.DocID = DD.DocID
                   AND DF.ForEach = 'Line Item'
            LEFT JOIN
            (SELECT EntityID, Company, InvoiceTO FROM Entity) ES
                ON DD.SupplierID = ES.EntityID
        WHERE DM.DocID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
              AND ISNULL(DD.ComponentOfLineID, 0) = 0
    END

    IF @TriggerDocument in ('Job')
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT DM.ProjectID,
               DM.ProjectID,
               @TriggerDocument as [DocType],
               LPS.Value as [DocStatus],
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],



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



               ISNULL(DM.ClientPo, '') as [Ref],
               isnull(DM.InvoiceEntityID, DM.EntityID),
               DM.EntityContactID as [EntityContactID],
               ES.EntityID,
               ES.InvoiceTo,
               DM.ProjectID,
               DM.DivID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
               DD.LineID,
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM PROJECTS DM
            LEFT JOIN Lookup LPS
                ON DM.ProjectStateID = LPS.LookupID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument = DF.TriggerDocument
                   AND LPS.Value like DF.TriggerStatus
            LEFT JOIN
            (SELECT DocID, LineID, SupplierID FROM JOB_Stock) DD
                ON DM.ProjectID = DD.DocID
                   AND DF.ForEach = 'Line Item'
            LEFT JOIN
            (SELECT EntityID, Company, InvoiceTO FROM Entity) ES
                ON DD.SupplierID = ES.EntityID
        WHERE ISNULL(DM.isJob,0) = 1 AND DM.ProjectID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivId = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

	IF @TriggerDocument in ('Project')
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT DM.ProjectID,
               DM.ProjectID,
               @TriggerDocument as [DocType],
               LPS.ProjectState as [DocStatus],
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
			   DM.ProjectName AS [Notes],
               ISNULL(DM.ClientPo, '') as [Ref],
               isnull(DM.InvoiceEntityID, DM.EntityID),
               DM.EntityContactID as [EntityContactID],
               DM.EntityID,
               DM.InvoiceEntityID,
               DM.ProjectID,
               DM.DivID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
               DD.ModuleID,
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM PROJECTS DM
            LEFT JOIN ProjectState LPS
                ON DM.ProjectStateID = LPS.ProjectStateID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument = DF.TriggerDocument
                   AND LPS.[ProjectState] like DF.TriggerStatus
            LEFT JOIN
            (SELECT ProjectID, ModuleID FROM Modules) DD
                ON DM.ProjectID = DD.ProjectID
                   AND DF.ForEach = 'Line Item'
        WHERE ISNULL(DM.isJob,0) = 0 AND DM.ProjectID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivId = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

	 IF @TriggerDocument in ( 'Lead', 'Deal' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            LeadID,
            DivisionID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT LD.LeadID,
               LD.LeadID,
               @TriggerDocument as [DocType],
               st.Value as [DocStatus],
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
              LD.Notes AS [Notes],
               ISNULL(LD.LeadName, '') as [Ref],
               LD.EntityID,
               LD.EntityContactID as [EntityContactID],
               LD.LeadID,
               LD.DivisionID,
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM LeadDetails LD
		LEFT JOIN Lookup sb
		on LD.SalesboardID = sb.LookupID
            LEFT JOIN Lookup st
                ON LD.StatusID = st.LookupID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument = DF.TriggerDocument
                   AND (CASE WHEN (ISNULL(LD.isDeal,0) = 1 AND @DealEnableSalesboard = 'TRUE') OR (ISNULL(LD.isDeal,0) = 0 AND @LeadEnableSalesboard = 'TRUE') THEN sb.Value + ' - ' ELSE '' END) + st.Value like DF.TriggerStatus
        WHERE LD.LeadID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      LD.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

    IF @TriggerDocument in ( 'Ticket' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            ROE,
            TaxTypeID,
            Tax,
            LineID,
            AddToExisting,
            BasedOnField,
            BasedOnValue,
            FutureDated,
            [Delivery],
            [Courier],
            [Address],
            [City],
            [Region],
            [Country],
            [Code],
			[TicketID]
        )
        SELECT T.TicketID,
               T.TicketID,
               'Ticket',
               LS.Value as [Status],
               @CreatedBy,
               UserID as [SalesRep],
               getdate(),
               getdate(),
               T.tMessage,
               ISNULL(T.ticketID, ''),
               null,
               null,
               null,
               t.EntityID,
               TC.EntityContactID,
               T.SupplierID,
               null as [SupplierEntityContactID],
               T.projectID,
               T.DivID,
               ER.Currency,
               ER.Rate,
               TT.TaxTypeID,
               TT.TaxPercentage,
               null as [LineID],
               DF.AddToExisting,
               DF.NamedFrom,
               DF.FutureDated,
               null as [BasedOnValue],
               0 as [Delivery],
               null as [Courier],
               isnull(TA.Address1, '') + isnull(TA.Address2 + char(13), '') + isnull(TA.Address3 + char(13), '') as [Address],
               TA.City,
               TA.[Region],
               TA.[Country],
               TA.[Code],
			   T.TicketID
        FROM Tickets T
            LEFT JOIN Lookup LS
                ON T.tStatus = LS.LookupID
            LEFT JOIN
            (
                SELECT EntityID,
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
                SELECT TicketID,
                       max(EntityContactID) as [EntityContactID]
                FROM TicketContacts
                GROUP BY TicketID
            ) TC
                ON T.ticketID = TC.TicketID
            LEFT JOIN
            (SELECT * FROM ExchangeRates) ER
                ON (
                       E.Currency = ER.ExchangeRateID
                       OR (
                              isnull(E.Currency, 0) = 0
                              AND ER.IsDefault = 1
                          )
                   )
            LEFT JOIN
            (SELECT * FROM AccTaxType) TT
                ON (
                       E.TaxTypeID = TT.TaxTypeID
                       OR (
                              isnull(E.TaxTypeID, 0) = 0
                              AND TT.IsDefault = 1
                          )
                   )
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument = DF.TriggerDocument
                   AND LS.Value like DF.TriggerStatus
            LEFT JOIN
            (
                SELECT TicketID,
                       max(TicketAddressID) as [TicketAddressID]
                FROM TicketAddress
                WHERE isnull(isTicketLocation, 0) = 1
                GROUP BY TicketID
            ) TAM
                ON T.ticketID = TAM.TicketID
            LEFT JOIN
            (SELECT * FROM TicketAddress) TA
                ON TAM.TicketAddressID = TA.TicketAddressID
        WHERE T.ticketID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      T.DivId = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

    IF @TriggerDocument in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            Other4,
            Other5,
            Other6,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated,
            [Delivery],
            [Courier],
            [Address],
            [City],
            [Region],
            [Country],
            [Code]
        )
        SELECT DM.DocID,
               DM.DocNo,
               DM.DocType,
               DM.DocStatus,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               DM.Memo as [Notes],
               ISNULL(DM.ClientPo, '') as [Ref],
               E.EntityID,
               E.InvoiceTo,
               DM.CreditorOther4,
               DM.CreditorOther5,
               DM.CreditorOther6,
               DM.EntityID,
               DM.AttentionOf as [SupplierEntityContactID],
               DM.ProjectID,
               DM.DivisionID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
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
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON DM.DocType like DF.TriggerDocument
                   AND DM.DocStatus = DF.TriggerStatus
            LEFT JOIN
            (SELECT DocID, LineID, ClientID FROM CREDITOR_DETAIL) DD
                ON DM.DocID = DD.DocID
                   AND DF.ForEach = 'Line Item'
            LEFT JOIN
            (SELECT EntityID, InvoiceTo FROM Entity) E
                ON DD.ClientID = E.EntityID
        WHERE DM.DocID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END


    IF @TriggerDocument in ( 'Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT DM.DocID,
               DM.DocNo,
               DM.DocType,
               DM.DocStatus,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               DM.Memo as [Notes],
               ISNULL(DM.ClientPo, '') as [Ref],
               DM.ClientID,
               DM.EntityContactID as [EntityContactID],
               DM.SupplierID,
               null as [SupplierEntityContactID],
               DM.ProjectID,
               DM.DivisionID,
               DM.Currency,
               DM.ROE,
               DM.TaxTypeID,
               Dm.Tax,
               DM.DocID as [LineID],
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM EXPENDITURE_MASTER DM
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON DM.DocType like DF.TriggerDocument
                   AND DM.DocStatus = DF.TriggerStatus
        WHERE DM.DocID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

    IF @TriggerDocument in ( 'Asset' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT DM.AssetID,
               DM.AssetID,
               'Asset' as [DocType],
               CASE
                   WHEN isDisposed = 1 THEN
                       'Disposed'
                   ELSE
                       'New'
               END as [DocStatus],
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               DM.Notes as [Notes],
               ISNULL(DM.SerialNo, '') as [Ref],
               PA.EntityID as [EntityID],
               PA.EntityContactID as [EntityContactID],
               DM.SupplierID as [SupplierEntityID],
               ES.InvoiceTo as [SupplierEntityContactID],
               PA.ProjectID as [ProjectID],
               DM.DivisionID,
               'R' as [Currency],
               1 as [ROE],
               null as [TaxTypeID],
               Dm.VatPerc,
               DM.AssetID as [LineID],
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM AccAsset DM
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON 'Asset' like DF.TriggerDocument
                   AND CASE
                           WHEN isDisposed = 1 THEN
                               'Disposed'
                           ELSE
                               'New'
                       END = DF.TriggerStatus
            LEFT JOIN
            (SELECT EntityID, InvoiceTo FROM Entity) ES
                ON DM.SupplierID = ES.EntityID
            LEFT JOIN
            (
                SELECT Max(ProjectAssetID) as [ProjectAssetID],
                       AssetID
                FROM ProjectAsset
                WHERE GETDATE()
                BETWEEN StartDate and EndDate
                GROUP BY AssetID
            ) PAM
                ON DM.AssetID = PAM.AssetID
            LEFT JOIN
            (SELECT * FROM ProjectAsset) PA
                ON PAM.ProjectAssetID = PA.ProjectAssetID
        WHERE DM.AssetID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      DM.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END



    IF @TriggerDocument in ( 'Action' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            AddToExisting,
            BasedOnField,
            FutureDated
        )
        SELECT A.ActivityID,
               A.ActivityID,
               'Action',
               LS.Value,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               A.Comments as [Notes],
               null as [Ref],
               null as [other4],
               null as [other5],
               null as [other6],
               A.EntityID,
               A.EntityContactID as [EntityContactID],
               null as [SupplierID],
               null as [SupplierContactID],
               null as [ProjectID],
               A.DivID,
               ER.Currency,
               ER.Rate,
               TT.TaxTypeID,
               TT.TaxPercentage,
               A.ActivityID as [LineID],
               DF.[AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM Activity A
            LEFT JOIN
            (SELECT * FROM lookup) LS
                ON A.ActivityOutcomeID = Ls.LookupID
            LEFT JOIN
            (SELECT EntityID, TaxTypeID, Currency FROM Entity) E
                ON A.EntityID = E.EntityID
            LEFT JOIN AccTaxType TT
                ON E.TaxTypeID = TT.TaxTypeID
            LEFT JOIN ExchangeRates ER
                ON E.Currency = ER.ExchangeRateID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON 'Action' like DF.TriggerDocument
                   AND LS.Value like DF.TriggerStatus
        WHERE A.ActivityID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      A.DivID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END


    IF @TriggerDocument in ( 'Call Log' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            AddToExisting,
            BasedOnField,
            FutureDated
        )
        SELECT CL.CallLogID,
               CL.CallLogID,
               'Call Log',
               LS.Value,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               CL.calldescription as [Notes],
               CL.CallSubject as [Ref],
               null as [other4],
               null as [other5],
               null as [other6],
               E.EntityID,
               CL.EntityContactID as [EntityContactID],
               null as [SupplierID],
               null as [SupplierContactID],
               CL.ProjectID as [ProjectID],
               CL.DivID,
               ER.Currency,
               ER.Rate,
               TT.TaxTypeID,
               TT.TaxPercentage,
               CL.CallLogID as [LineID],
               DF.[AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM CallLog CL
            LEFT JOIN
            (SELECT * FROM lookup) LS
                ON CL.BusResID = Ls.LookupID
            LEFT JOIN
            (SELECT EntityContactID, EntityId FROM EntityContact) EC
                ON CL.EntityContactID = EC.EntityContactID
            LEFT JOIN
            (SELECT EntityID, TaxTypeID, Currency FROM Entity) E
                ON EC.EntityID = E.EntityID
            LEFT JOIN AccTaxType TT
                ON E.TaxTypeID = TT.TaxTypeID
            LEFT JOIN ExchangeRates ER
                ON E.Currency = ER.ExchangeRateID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON 'Call Log' like DF.TriggerDocument
                   AND LS.Value like DF.TriggerStatus
        WHERE CL.CallLogID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      CL.DivID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END



    IF @TriggerDocument in ( 'Opportunity' )
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            Other4,
            Other5,
            Other6,
            EntityID,
            EntityContactID,
            SupplierEntityID,
            SupplierEntityContactID,
            ProjectID,
            DivisionID,
            Currency,
            Roe,
            TaxTypeID,
            Tax,
            LineID,
            AddToExisting,
            BasedOnField,
            FutureDated
        )
        SELECT O.OpportunityID,
               O.OpportunityID,
               'Opportunity',
               LS.Value,
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               O.Notes as [Notes],
               O.Product as [Ref],
               null as [other4],
               null as [other5],
               null as [other6],
               E.EntityID,
               EC.EntityContactID as [EntityContactID],
               null as [SupplierID],
               null as [SupplierContactID],
               null as [ProjectID],
               O.DivisionID,
               ER.Currency,
               ER.Rate,
               TT.TaxTypeID,
               TT.TaxPercentage,
               O.OpportunityID as [LineID],
               DF.[AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM Opportunities O
            LEFT JOIN
            (
                SELECT max(logID) as [LogID],
                       oppertunityID
                FROM OppertunityStatusLog
                WHERE oppertunityID = @TriggerDocID
                group by oppertunityID
            ) OSL
                ON O.OpportunityID = OSL.oppertunityID
            LEFT JOIN
            (SELECT * FROM OppertunityStatusLog) OSL2
                ON OSL.LogID = OSL2.LogID
            LEFT JOIN
            (SELECT * FROM lookup) LS
                ON OSL2.StatusID = Ls.LookupID
            LEFT JOIN
            (
                SELECT top 1
                    ContactID
                FROM OpportunitiesContacts
                WHERE OpportunityID = @TriggerDocID
            ) OC
                ON OC.ContactID is not null
            LEFT JOIN
            (SELECT EntityContactID, EntityId FROM EntityContact) EC
                ON OC.ContactID = EC.EntityContactID
            LEFT JOIN
            (SELECT EntityID, TaxTypeID, Currency FROM Entity) E
                ON O.EntityID = E.EntityID
            LEFT JOIN AccTaxType TT
                ON E.TaxTypeID = TT.TaxTypeID
            LEFT JOIN ExchangeRates ER
                ON E.Currency = ER.ExchangeRateID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON 'Opportunity' like DF.TriggerDocument
                   AND LS.Value like DF.TriggerStatus
        WHERE O.OpportunityID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      O.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END

	IF @TriggerDocument in ('Fleet')
    BEGIN
        INSERT INTO #MasterTable
        (
            DocID,
            DocNo,
            DocType,
            DocStatus,
            CreatedBy,
            SalesRepID,
            DateCreated,
            LastUpdated,
            Notes,
            Ref,
            EntityID,
            EntityContactID,
            LeadID,
            DivisionID,
            [AddToExisting],
            BasedOnField,
            FutureDated
        )
        SELECT FD.fleetID,
               FD.fleetID,
               @TriggerDocument as [DocType],
               st.Value as [DocStatus],
               @CreatedBy as [CreatedBy],
               @CreatedBy as [SalesRepiID],
               getdate() as [DateCreated],
               getdate() as [LastUpdated],
               FD.FullDescription AS [Notes],
               ISNULL(FD.RegNum, '') as [Ref],
               FD.EntityID,
               FD.EntityContactID as [EntityContactID],
               FD.fleetID,
               FD.DivisionID,
               [AddToExisting],
               DF.NamedFrom,
               DF.FutureDated
        FROM FleetDetails FD
            LEFT JOIN Lookup st
                ON FD.StatusID = st.LookupID
            LEFT JOIN
            (SELECT * FROM DocumentFlow WHERE DocumentFlowID = @DocumentFlowID) DF
                ON @TriggerDocument = DF.TriggerDocument
                   AND st.Value like DF.TriggerStatus
        WHERE FD.fleetID = @TriggerDocID
              AND DF.DocumentFlowID is not null
              AND (
                      FD.DivisionID = @DivID
                      or isnull(@DivID, 0) = 0
                  )
    END


    /*******************************************************************************************************      
Get the trigger document's line item details and put it into a generic line table:
*******************************************************************************************************/

    IF @TriggerDocument in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' )
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc
        )
        SELECT DD.LineID,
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
               DD.Rank,
               DD.SupplierID,
               DD.AssetID,
               DD.StockBatchID,
               DD.ProjectID,
               LST.Value,
               LSST.Value,
               DD.PriceCategoryID,
               DD.DivisionID,
               DD.ReportCategoryID,
               DD.HandlingFeePerc
        FROM DEBTOR_DETAIL DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
            LEFT JOIN #MASTERTABLE MT
                ON DD.docID = MT.DocID
                   AND (
                           DD.LineID = MT.LineID
                           OR isnull(MT.LineID, 0) = 0
                       )
        WHERE DD.DocID = @TriggerDocID
              AND ISNULL(DD.ComponentOfLineID, 0) = 0
    END

    IF @TriggerDocument in ( 'Quote', 'Cost Esitmate Detail', 'B2BSales' )
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc,
            ETADate
        )
        SELECT DD.LineID,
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
               DD.Rank,
               DD.SupplierID,
               DD.AssetID,
               DD.StockBatchID,
               DD.ProjectID,
               LST.Value,
               LSST.Value,
               DD.PriceCategoryID,
               DD.DivisionID,
               DD.ReportCategoryID,
               DD.HandlingFeePerc,
               DD.ETADate
        FROM COST_ESTIMATE_DETAIL DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
        WHERE DD.DocID = @TriggerDocID
              AND ISNULL(DD.ComponentOfLineID, 0) = 0
    END

    IF @TriggerDocument in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note' )
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc
        )
        SELECT DD.LineID,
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
               0 as [IsMarginBased],
               0 as [MarkupPerc],
               0 as [WastePerc],
               DD.Comments,
               DD.ContainerID,
               DD.GroupName,
               DD.ComponentOfLineID,
               DD.Rank,
               DD.ClientID,
               DD.AssetID,
               DD.StockBatchID,
               DD.ProjectID,
               LST.Value,
               LSST.Value,
               DD.PriceCategoryID,
               DD.DivisionID,
               DD.ReportCategoryID,
               0 as [HandlingFeePerc]
        FROM CREDITOR_DETAIL DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
        WHERE DD.DocID = @TriggerDocID
    END

    IF @TriggerDocument in ('Job')
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc,
            WaybillNum
        )
        SELECT DD.LineID,
               DD.DocID,
               DD.StockID,
               DD.StockCode,
               DD.StockDescription,
               IsNull(DD.ActQTY, DD.QTY),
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
               DD.Rank,
               DD.SupplierID,
               DD.AssetID,
               DD.StockBatchID,
               DD.DocID,
               LST.Value,
               LSST.Value,
               DD.PriceCategoryID,
               DD.DivisionID,
               DD.ReportCategoryID,
               0 as [HandlingFeePerc],
               P.ClientPO
        FROM Job_Stock DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
            LEFT JOIN Projects P
                ON P.ProjectID = DD.DocID
        WHERE DD.DocID = @TriggerDocID
    END

	IF @TriggerDocument in ( 'Lead', 'Deal' )
    BEGIN
        --No real detail lines, but this SP needs to have line items for each master doc to be able to process correctly.
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            Comments,
            LeadID
        )
        SELECT MT.DocID,
               MT.DocId,
               MT.Notes as [comments],
               MT.LeadID
        FROM #MasterTable MT
        WHERE MT.DocID = @TriggerDocID
              AND MT.DocType = @TriggerDocument
    END

    IF @TriggerDocument in ( 'Asset' )
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc
        )
        SELECT DD.AssetID,
               DD.AssetID,
               DD.StockID,
               STK.StockCode,
               STK.StockDescription,
               1 as [Qty],
               DD.Cost,
               DD.Cost,
               0 as [DiscPerc],
               null as [TaxTypeID],
               DD.VatPerc,
               0 as [IsMarginBased],
               0 as [MarkupPerc],
               0 as [WastePerc],
               DD.Notes,
               null as [ContainerID],
               null as [GroupName],
               null as [ComponentOfLineID],
               1 as [Rank],
               null as [SupplierID],
               DD.AssetID,
               null as [StockBatchID],
               null as [ProjectID],
               LST.Value,
               LSST.Value,
               null as [PriceCategoryID],
               DD.DivisionID,
               DD.ReportCategoryID,
               0 as [HandlingFeePerc]
        FROM AccAsset DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
        WHERE DD.DocID = @TriggerDocID
    END

    IF @TriggerDocument in ( 'Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer' )
    BEGIN
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            StockID,
            StockCode,
            StockDescription,
            Qty,
            CostPriceEx,
            PriceEx,
            DiscPerc,
            TaxTypeID,
            Tax,
            IsMarginBased,
            MarkupPerc,
            WastePerc,
            Comments,
            ContainerID,
            GroupName,
            ComponentOfLineID,
            [Rank],
            SupplierID,
            AssetID,
            StockBatchId,
            ProjectID,
            StockType,
            StockSubType,
            PriceCategoryID,
            DivisionID,
            ReportCategoryID,
            HandlingFeePerc
        )
        SELECT DD.DocID,
               DD.DocID,
               DD.StockID,
               DD.StockCode,
               DD.StockDescription,
               DD.Qty,
               DD.CostPriceEx,
               DD.PriceEx,
               0 as [DiscPerc],
               DD.TaxTypeID,
               DD.Tax,
               0 as [IsMarginBased],
               0 as [MarkupPerc],
               0 as [WastePerc],
               DD.Comments,
               DD.FromContainerID,
               null as [GroupName],
               null as [ComponentOfLineID],
               1 as [Rank],
               DD.SupplierID,
               DD.AssetID,
               DD.StockBatchID,
               DD.ProjectID,
               LST.Value,
               LSST.Value,
               DD.PriceCategoryID,
               DD.DivisionID,
               DD.ReportCategoryID,
               0 as [HandlingFeePerc]
        FROM EXPENDITURE_MASTER DD
            LEFT JOIN
            (SELECT * FROM AccStock) STK
                ON DD.StockID = STK.StockID
            LEFT JOIN Lookup LST
                ON STK.StockType = LST.LookupID
            LEFT JOIN LinkLookup LSST
                ON STK.SubTypeID = LSST.LinkLookupID
        WHERE DD.DocID = @TriggerDocID
    END

    IF @TriggerDocument in ( 'Call Log', 'Opportunity', 'Action' )
    BEGIN
        --No real detail lines, but this SP needs to have line items for each master doc to be able to process correctly.
        INSERT INTO #DetailTable
        (
            LineID,
            DocID,
            Comments,
            ProjectID
        )
        SELECT MT.DocID,
               MT.DocId,
               MT.Notes as [comments],
               MT.ProjectID
        FROM #MasterTable MT
        WHERE MT.DocID = @TriggerDocID
              AND MT.DocType = @TriggerDocument
    END



    /*******************************************************************************************************      
Filter the Detail table based on the where clause
*******************************************************************************************************/
    IF @Where <> ''
    BEGIN
        SET @SSQL
            = 'DELETE FROM #DetailTable WHERE TempLineID NOT IN (SELECT TempLineID FROM #DetailTable ' + @Where + ')'
        EXEC (@SSQL)
    END



    /*******************************************************************************************************      
Set the "based on" value that will be the cornerstone of the new record
*******************************************************************************************************/

    UPDATE #MasterTable
    SET BasedOnValue = CASE BasedOnField
                           WHEN 'Comments' THEN
                               DT.Comments
                           WHEN 'Notes' THEN
                               MT.Notes
                           WHEN 'Stock Code' THEN
                               DT.StockCode
                           WHEN 'Stock Description' THEN
                               DT.StockDescription
                           WHEN 'Group Name' THEN
                               DT.GroupName
                           WHEN 'Reference' THEN
                               MT.Ref
                           WHEN 'Stock Type' THEN
                               DT.StockType
                           WHEN 'Stock Sub Type' THEN
                               DT.StockSubType
                           WHEN 'Client' THEN
                           (
                               SELECT Top 1 Company from Entity where entityid = MT.EntityID
                           )
                           WHEN 'Supplier' THEN
                           (
                               SELECT Top 1 Company from Entity where entityid = MT.SupplierEntityID
                           )
                           WHEN 'Project Name' THEN
                           (
                               SELECT Top 1 ProjectName from Projects where ProjectID = MT.ProjectID
                           )
                           WHEN 'Project Number' THEN
                           (
                               SELECT Top 1 ProjectNum from Projects where ProjectID = MT.ProjectID
                           )
                       END collate database_default
    FROM #MasterTable MT
        LEFT JOIN #DetailTable DT
            ON MT.DocID = DT.DocID
               AND MT.DocType = @TriggerDocument
               AND (
                       MT.LineID = DT.LineID
                       OR isnull(MT.LineID, 0) = 0
                   )


    DELETE FROM #MasterTable
    where BasedOnValue is null -- AND DocType not in ('Call Log', 'Opportunity', 'Action')


    /*******************************************************************************************************      
Use the generic MASTER  tables to insert data into the target section's MASTER tables, then do the same for the DETAIL tables:
*******************************************************************************************************/
    SET @CurrentDocID = 0
    SET @NewDocumentType =
    (
        SELECT NewDocument
        FROM DocumentFlow
        where DocumentFlowID = @DocumentFlowID
    )
    SET @CurrentDocID =
    (
        SELECT min(TempDocID)
        FROM #MasterTable
        WHERE TempDocID is not null
              AND TempDocID > isnull(@CurrentDocID, 0)
    )
    --Step through each document to be created individually.
    WHILE @CurrentDocID is not null
    BEGIN
        IF @NewDocumentType in ( 'Asset' )
        BEGIN

            INSERT INTO AccAsset
            (
                StockID,
                DateAquired,
                SerialNo,
                Notes,
                DocID,
                DepRate,
                DivisionID,
                DateCreated,
                CreatedBy,
                AssetTypeID,
                IsDisposed,
                ActualDateAcquired,
                SupplierID
            )
            OUTPUT INSERTED.[AssetID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT DT.StockID,
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.BasedONValue,
                   MT.Notes,
                   CASE
                       WHEN @TriggerDocument = 'Supplier Invoice' THEN
                           MT.DocID
                       ELSE
                           null
                   END,
                   0,
                   MT.DivisionID,
                   MT.DateCreated,
                   MT.CreatedBy,
                   STK.StockType,
                   0,
                   MT.DateCreated,
                   MT.SupplierEntityID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT DocID,
                           Min(StockID) as [StockID]
                    FROM #DetailTable
                    GROUP BY DocID
                ) DT
                    ON MT.DocID = DT.DocID
                LEFT JOIN
                (SELECT StockID, StockType FROM AccStock) STK
                    ON DT.StockID = STK.StockID
                LEFT JOIN
                (SELECT * FROM AccAsset WHERE isnull(isDisposed, 0) = 0) A
                    ON A.SerialNo like MT.BasedOnValue collate database_default
            WHERE MT.TempDocID = @CurrentDocID
                  AND A.AssetID is null
                  AND isnull(MT.BasedOnValue, '') <> ''

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(AssetID) as [DocID],
                           DivisionID,
                           SerialNo
                    FROM AccASSET
                    WHERE isnull(IsDisposed, 0) = 0
                    GROUP BY DivisionID,
                             SerialNo
                ) DM
                    ON MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.SerialNo collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            --Link the asset to the client
            INSERT INTO ProjectAsset
            (
                AssetID,
                EntityID,
                StartDate,
                EndDate,
                ContainerID,
                DivID,
                EntityContactID
            )
            SELECT N.IDNew,
                   MT.EntityID,
                   getdate(),
                   '9999/12/31',
                   LLC.ContainerID,
                   MT.DivisionID,
                   MT.EntityContactID
            FROM #MasterTable MT
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
                LEFT JOIN
                (SELECT Distinct AssetID, EntityID FROM ProjectAsset) PA
                    ON N.IDNew = PA.AssetID
                       AND MT.EntityID = PA.EntityID
                LEFT JOIN
                (
                    SELECT Min(LinkLookupID) as [ContainerID],
                           LinkedTo
                    FROM LinkLookup
                    WHERE Class Like 'StockContainer'
                    GROUP BY LinkedTo
                ) LLC
                    ON MT.DivisionID = LLC.LinkedTo
            WHERE MT.TempDocID = @CurrentDocID
                  AND PA.AssetID is null

        --No detail tables, so no need to write detail lines
        END


        IF @NewDocumentType in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' )
        BEGIN
            --Create new Master Doc
            INSERT INTO DEBTOR_MASTER
            (
                CreatedBy,
                DateCreated,
                DateCompleted,
                EntityID,
                DocType,
                DocStatus,
                Memo,
                SalesRepID,
                LastUpdated,
                ProjectID,
                DivisionID,
                Currency,
                ROE,
                TaxTypeID,
                Tax,
                AttentionOf,
                CEDocID,
                ClientPo,
                other4,
                other5,
                other6,
                PreviousDocID,
                [Delivery],
                [Courier],
                [Address],
                [City],
                [Region],
                [Country],
                [Code],
                DueDate,
                ETA
            )
            OUTPUT INSERTED.[DocID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   getdate(),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.EntityID,
                   @NewDocumentType,
                   CASE
                       WHEN @NewDocumentType in ( 'Sales Order' ) THEN /*'Accepted'*/
                           'Open'
                       ELSE
                           'Open'
                   END,
                   MT.Notes,
                   MT.CreatedBy,
                   getdate(),
                   MT.ProjectID,
                   MT.DivisionID,
                   MT.Currency,
                   MT.ROE,
                   MT.TaxTypeID,
                   MT.Tax,
                   MT.EntityContactID,
                   CASE
                       WHEN @TriggerDocument in ( 'Cost Estimate', 'Quote' ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END as [CEDocID],
                   MT.BasedOnValue,
                   MT.Other4,
                   MT.Other5,
                   MT.Other6,
                   CASE
                       WHEN @TriggerDocument in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END as [PreviousDocID],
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
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID,
                           ClientPO
                    FROM DEBTOR_MASTER
                    WHERE DocType = @NewDocumentType
                          AND DocStatus in ( 'Open' )
                    GROUP BY EntityID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND isnull(MT.BasedOnValue, '') like isnull(DM.ClientPO, '') collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID,
                           ClientPO
                    FROM DEBTOR_MASTER
                    WHERE DocType = @NewDocumentType
                          AND DocStatus in ( 'Open' )
                    GROUP BY EntityID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            --Create Doc Details
            INSERT INTO DEBTOR_DETAIL
            (
                DocID,
                StockID,
                StockCode,
                StockDescription,
                Qty,
                PriceCategoryID,
                CostPriceEx,
                PriceEx,
                DiscPerc,
                TaxTypeID,
                Tax,
                IsMArginBased,
                MarkupPerc,
                WastePerc,
                Comments,
                ContainerID,
                GroupName,
                ComponentOfLineID,
                Rank,
                SupplierID,
                ClientID,
                ProjectID,
                DivisionID,
                ReportCategoryID,
                AssetID,
                StockBatchID,
                HandlingFeePerc,
                WaybillNum,
                ETADate
            )
            SELECT N.IDNew as [NewID],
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
                   null as [ComponentOfLineID],
                   DD.Rank,
                   CASE
                       WHEN DD.SupplierID = 0 THEN
                           null
                       ELSE
                           DD.SupplierID
                   END,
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
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null

        END

        IF @NewDocumentType in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note' )
        BEGIN
            --Create new Master doc
            INSERT INTO CREDITOR_MASTER
            (
                CreatedBy,
                DateCreated,
                DateCompleted,
                EntityID,
                DocType,
                DocStatus,
                Memo,
                SalesRepID,
                LastUpdated,
                ProjectID,
                DivisionID,
                Currency,
                ROE,
                TaxTypeID,
                Tax,
                AttentionOf,
                ClientPo,
                CreditorOther4,
                CreditorOther5,
                CreditorOther6,
                PreviousDocID,
                [Delivery],
                [Courier],
                [Address],
                [City],
                [Region],
                [Country],
                [Code]
            )
            OUTPUT INSERTED.[DocID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   getdate(),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.SupplierEntityID,
                   @NewDocumentType,
                   'Open',
                   MT.Notes,
                   MT.CreatedBy,
                   getdate(),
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
                   CASE
                       WHEN @TriggerDocument in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note',
                                                  'Goods Received Note'
                                                ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END,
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
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           ProjectID,
                           DivisionID,
                           ClientPO
                    FROM CREDITOR_MASTER
                    WHERE DocType = @NewDocumentType
                          AND DocStatus = 'Open'
                    GROUP BY EntityID,
                             ProjectID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID,
                           ClientPO
                    FROM CREDITOR_MASTER
                    WHERE DocType = @NewDocumentType
                          AND DocStatus in ( 'Open' )
                    GROUP BY EntityID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            --Create Doc Details
            INSERT INTO CREDITOR_DETAIL
            (
                DocID,
                StockID,
                StockCode,
                StockDescription,
                Qty,
                PriceCategoryID,
                CostPriceEx,
                PriceEx,
                DiscPerc,
                TaxTypeID,
                Tax,
                Comments,
                ContainerID,
                GroupName,
                ComponentOfLineID,
                Rank,
                ClientID,
                ProjectID,
                DivisionID,
                ReportCategoryID,
                AssetID,
                StockBatchID,
                HandlingFeePerc
            )
            SELECT N.IDNew as [NewID],
                   DD.StockID,
                   DD.StockCode,
                   DD.StockDescription,
                   DD.Qty / isnull(STK.SoldByToPurchasedByRatio, 1),
                   DD.PriceCategoryID,
                   DD.CostPriceEx,
                   DD.CostPriceEx,
                   DD.DiscPerc,
                   DD.TaxTypeID,
                   DD.Tax,
                   DD.Comments,
                   DD.ContainerID,
                   DD.GroupName,
                   null as [ComponentOfLineID],
                   DD.Rank,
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
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN
                (SELECT StockID, SoldByToPurchasedByRatio FROM AccStock) STK
                    ON DD.StockID = STK.StockID
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null
        END

        IF @NewDocumentType in ( 'Quote', 'Cost Estimate' )
        BEGIN
            --Create new Master Doc
            INSERT INTO COST_ESTIMATE_MASTER
            (
                CreatedBy,
                DateCreated,
                DateCompleted,
                EntityID,
                DocStatus,
                Memo,
                SalesRepID,
                LastUpdated,
                ProjectID,
                DivisionID,
                Currency,
                ROE,
                TaxTypeID,
                Tax,
                AttentionOf,
                ClientPo,
                PreviousDocID,
                [Delivery],
                [Courier],
                [Address],
                [City],
                [Region],
                [Country],
                [Code],
				[TicketID]
            )
            OUTPUT INSERTED.[DocID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   getdate(),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.EntityID,
                   'Open',
                   MT.Notes,
                   MT.CreatedBy,
                   getdate(),
                   MT.ProjectID,
                   MT.DivisionID,
                   MT.Currency,
                   MT.ROE,
                   MT.TaxTypeID,
                   MT.Tax,
                   MT.EntityContactID,
                   MT.BasedOnValue,
                   CASE
                       WHEN @TriggerDocument in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END as [PreviousDocID],
                   MT.[Delivery],
                   MT.[Courier],
                   MT.[Address],
                   MT.[City],
                   MT.[Region],
                   MT.[Country],
                   MT.[Code],
				   MT.[TicketID]
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID,
                           ClientPO
                    FROM DEBTOR_MASTER
                    WHERE DocType = @NewDocumentType
                          AND DocStatus in ( 'Open' )
                    GROUP BY EntityID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND isnull(MT.BasedOnValue, '') like isnull(DM.ClientPO, '') collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID,
                           ClientPO
                    FROM COST_ESTIMATE_MASTER
                    WHERE DocStatus in ( 'Open' )
                    GROUP BY EntityID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            --Create Doc Details
            INSERT INTO COST_ESTIMATE_DETAIL
            (
                DocID,
                StockID,
                StockCode,
                StockDescription,
                Qty,
                PriceCategoryID,
                CostPriceEx,
                PriceEx,
                DiscPerc,
                TaxTypeID,
                Tax,
                IsMArginBased,
                MarkupPerc,
                WastePerc,
                Comments,
                ContainerID,
                GroupName,
                ComponentOfLineID,
                Rank,
                SupplierID,
                ClientID,
                ProjectID,
                DivisionID,
                ReportCategoryID,
                AssetID,
                StockBatchID,
                HandlingFeePerc
            )
            SELECT N.IDNew as [NewID],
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
                   null as [ComponentOfLineID],
                   DD.Rank,
                   CASE
                       WHEN DD.SupplierID = 0 THEN
                           null
                       ELSE
                           DD.SupplierID
                   END,
                   DD.EntityID,
                   DD.ProjectID,
                   DD.DivisionID,
                   DD.ReportCategoryID,
                   DD.AssetID,
                   DD.StockBatchID,
                   DD.HandlingFeePerc
            FROM #DetailTable DD
                LEFT JOIN #MasterTable MT
                    ON DD.DocID = MT.DocID
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null

        END

        IF @NewDocumentType in ( 'Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer' )
        BEGIN
            INSERT INTO EXPENDITURE_MASTER
            (
                CreatedBy,
                DateCreated,
                DateCompleted,
                LastUpdated,
                DocType,
                DocStatus,
                ClientPO,
                Memo,
                PreviousDocID,
                ClientID,
                SupplierID,
                StockID,
                StockCode,
                StockDescription,
                Currency,
                ROE,
                Qty,
                TaxTypeID,
                Tax,
                DivisionID,
                ProjectID,
                PODocID,
                Comments,
                ActualClaimDate,
                SupplierName
            )
            OUTPUT INSERTED.[DocID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   getdate(),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   getdate(),
                   @NewDocumentType,
                   'Open',
                   MT.BasedOnValue,
                   MT.Notes,
                   CASE
                       WHEN @TriggerDocument in ( 'Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer' ) THEN
                           MT.DocID
                       Else
                           null
                   END,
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
                       WHEN @TriggerDocument in ( 'Purchase Order' ) THEN
                           MT.DocID
                       Else
                           Null
                   END as [PODocID],
                   DT.Comments,
                   MT.DateCreated,
                   (
                       SELECT Top 1 Company FROM Entity where Entityid = MT.SupplierEntityID
                   )
            FROM #MasterTable MT
                LEFT JOIN #DetailTable DT
                    ON DT.DocID = MT.DocID
                       AND (
                               DT.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
            WHERE MT.TempDocID = @CurrentDocID


        -- No line item details so no need to import from #DetailsTable
        END

        IF @NewDocumentType in ( 'Multi-Billing' )
        BEGIN
            INSERT INTO BILLING_MASTER
            (
                CreatedBy,
                DateCreated,
                DateCompleted,
                EntityID,
                DocType,
                DocStatus,
                PreviousDocID,
                SalesRepID,
                ClientPO,
                other4,
                other5,
                other6,
                LastUpdated,
                ProjectID,
                DivisionID,
                Currency,
                Roe,
                TaxTypeID,
                Tax,
                AttentionOf,
                NeverExpire,
                StartDate,
                EndDate,
                OCInterval,
                IsCreditor,
                Descr
            )
            OUTPUT INSERTED.[DocID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   getdate(),
                   MT.DateCreated,
                   CASE
                       WHEN @NewDocumentType in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note',
                                                  'Goods Received Note'
                                                ) THEN
                           MT.SupplierEntityID
                       ELSE
                           MT.EntityID
                   END,
                   CASE
                       WHEN @NewDocumentType in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note',
                                                  'Goods Received Note'
                                                ) THEN
                           'Supplier Invoice'
                       ELSE
                           'Invoice'
                   END,
                   'Active',
                   MT.DocID,
                   MT.CreatedBy,
                   MT.Ref,
                   MT.Other4,
                   MT.Other5,
                   MT.Other6,
                   getdate(),
                   MT.ProjectID,
                   MT.DivisionID,
                   MT.Currency,
                   MT.ROE,
                   MT.TaxTypeID,
                   MT.Tax,
                   CASE
                       WHEN @NewDocumentType in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note',
                                                  'Goods Received Note'
                                                ) THEN
                           MT.SupplierEntityContactID
                       ELSE
                           EntityContactID
                   END,
                   1 as [NeverExpire],
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated) as [StartDate],
                   dateAdd(month, isnull(MT.FutureDated, 0) + 12, MT.DateCreated) as [EndDate],
                   'Monthly',
                   CASE
                       WHEN @NewDocumentType in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note',
                                                  'Goods Received Note'
                                                ) THEN
                           1
                       ELSE
                           0
                   END,
                   MT.BasedOnValue
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           ProjectID,
                           DivisionID,
                           ClientPO
                    FROM BILLING_MASTER
                    WHERE DocStatus = 'Active'
                    GROUP BY EntityID,
                             ProjectID,
                             DivisionID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
            /*AND isnull(MT.BasedOnValue,'') like isnull(DM.Descr,'')  collate database_default*/
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(DocID) as [DocID],
                           EntityID,
                           DivisionID /*, Descr*/
                    FROM BILLING_MASTER
                    WHERE DocStatus in ( 'Active' )
                    GROUP BY EntityID,
                             DivisionID /*,Descr*/
                ) DM
                    ON MT.EntityID = DM.EntityID --  AND MT.DivisionID = DM.DivisionID /*AND MT.BasedOnValue like DM.Descr collate Database_Default*/
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )


            --Create Doc Details
            INSERT INTO BILLING_DETAIL
            (
                DocID,
                StockID,
                StockCode,
                StockDescription,
                Qty,
                PriceCategoryID,
                CostPriceEx,
                PriceEx,
                DiscPerc,
                TaxTypeID,
                Tax,
                IsMArginBased,
                MarkupPerc,
                WastePerc,
                Comments,
                ContainerID,
                GroupName,
                Rank,
                SupplierID,
                ClientID,
                ProjectID,
                DivisionID,
                ReportCategoryID,
                AssetID,
                StockBatchID,
                HandlingFeePerc
            )
            SELECT N.IDNew as [NewID],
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
                   DD.Rank,
                   DD.SupplierID,
                   DD.EntityID,
                   DD.ProjectID,
                   DD.DivisionID,
                   DD.ReportCategoryID,
                   CASE
                       WHEN DD.AssetID = 0 THEN
                           null
                       ELSE
                           DD.AssetID
                   END,
                   DD.StockBatchID,
                   DD.HandlingFeePerc
            FROM #DetailTable DD
                LEFT JOIN #MasterTable MT
                    ON DD.DocID = MT.DocID
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null
        END


        IF @NewDocumentType in ( 'Job' )
        BEGIN
            INSERT INTO Projects
            (
                EntityID,
                EntityContactID,
                ProjectName,
                DateStart,
                DateEnd,
                ProjectNotes,
                DateAdded,
                IsComplete,
                isJob,
                ClientPo,
                DivID,
                CEDocID,
                DateModified,
                ModifiedBy,
                ProjectNum,
                CreatedBy,
                BillingStatusID,
                ProjectStateID,
                FromDoc,
                FromDocID,
				TicketID
            )
            OUTPUT INSERTED.[ProjectID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.EntityID,
                   MT.EntityContactID,
                   MT.BasedOnValue,
                   convert(Varchar, dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated), 111) as [DateStart],
                   convert(Varchar, dateAdd(HOUR, isnull(MT.FutureDated, 0) + 1, MT.DateCreated), 111) as [DateEnd],
                   MT.Notes,
                   getdate(),
                   0,
                   1 as [Is Job],
                   MT.Ref,
                   MT.DivisionID,
                   CASE
                       WHEN @TriggerDocument in ( 'Cost Estimate', 'Quote' ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END,
                   Getdate(),
                   @CreatedBy,
                   MT.BasedOnValue,
                   @CreatedBy,
                   0,
                   (
                       SELECT min(LookupID)
                       FROM Lookup
                       where class like 'ProjectState'
                             and (
                                     Isdefault = 1
                                     OR (
                                            ltrim(rtrim(value)) like 'New'
                                            OR ltrim(rtrim(value)) like 'Open'
                                        )
                                 )
                   ),
                   @TriggerDocument,
                   MT.DocID,
				   MT.TicketID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(ProjectID) as [DocID],
                           EntityID,
                           DivID,
                           ProjectName
                    FROM Projects
                    WHERE isnull(IsComplete, 0) = 0
                          and isnull(isjob, 0) = 1
                    GROUP BY EntityID,
                             DivID,
                             ProjectName
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivID
                       AND MT.BasedOnValue like DM.ProjectName collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(ProjectID) as [DocID],
                           EntityID,
                           DivID as [DivisionID],
                           ProjectNum as [ClientPo]
                    FROM Projects
                    WHERE isJob = 1
                          AND isnull(IsComplete, 0) = 0
                    GROUP BY EntityID,
                             DivID,
                             ProjectNum
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )



            --Create Doc Details
            INSERT INTO Job_Stock
            (
                DocID,
                StockID,
                StockCode,
                StockDescription,
                Qty,
                PriceCategoryID,
                CostPriceEx,
                PriceEx,
                DiscPerc,
                TaxTypeID,
                Tax,
                IsMArginBased,
                MarkupPerc,
                WastePerc,
                Comments,
                ContainerID,
                GroupName,
                ComponentOfLineID,
                Rank,
                SupplierID,
                ClientID,
                ProjectID,
                DivisionID,
                ReportCategoryID,
                AssetID,
                StockBatchID
            )
            SELECT N.IDNew as [NewID],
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
                   null as [ComponentOfLineID],
                   DD.Rank,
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
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null
        END

        IF @NewDocumentType in ( 'Project' )
        BEGIN
            INSERT INTO Projects
            (
                EntityID,
                EntityContactID,
                ProjectName,
                DateStart,
                DateEnd,
                ProjectNotes,
                DateAdded,
                IsComplete,
                isJob,
                ClientPo,
                DivID,
                CEDocID,
                DateModified,
                ModifiedBy,
                ProjectNum,
                CreatedBy,
                BillingStatusID,
                ProjectStateID
            )
            OUTPUT INSERTED.[ProjectID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.EntityID,
                   MT.EntityContactID,
                   MT.BasedOnValue,
                   convert(Varchar, dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated), 111) as [DateStart],
                   convert(Varchar, dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated), 111) as [DateEnd],
                   MT.Notes,
                   getdate(),
                   0,
                   0 as [Is Job],
                   MT.Ref,
                   MT.DivisionID,
                   CASE
                       WHEN @TriggerDocument in ( 'Cost Estimate', 'Quote' ) THEN
                           MT.DocID
                       ELSE
                           Null
                   END,
                   Getdate(),
                   @CreatedBy,
                   MT.BasedOnValue,
                   @CreatedBy,
                   0,
                   (
                       SELECT min(ProjectStateID)
                       FROM ProjectState
                       where  (
                                     ltrim(rtrim([ProjectState])) like 'Active'
                                     OR ltrim(rtrim([ProjectState])) like 'Pending'
                                 )
                   )
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(ProjectID) as [DocID],
                           EntityID,
                           DivID,
                           ProjectName
                    FROM Projects
                    WHERE isnull(IsComplete, 0) = 0
                          AND isnull(isJob, 0) = 0
                    GROUP BY EntityID,
                             DivID,
                             ProjectName
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivID
                       AND MT.BasedOnValue like DM.ProjectName collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND CASE
                          WHEN isnull(MT.AddToExisting, 0) = 0 THEN
                              0
                          ELSE
                              CASE
                                  WHEN isnull(MT.AddToExisting, 0) = 1
                                       AND isnull(DM.DocID, 0) = 0 THEN
                                      0
                                  ELSE
                                      1
                              END
                      END = 0

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max(ProjectID) as [DocID],
                           EntityID,
                           DivID as [DivisionID],
                           ClientPO
                    FROM Projects
                    WHERE isnull(isJob, 0) = 0
                          AND isnull(IsComplete, 0) = 0
                    GROUP BY EntityID,
                             DivID,
                             ClientPO
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
                       AND MT.BasedOnValue like DM.ClientPO collate Database_Default
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            --Create Doc Details
            INSERT INTO Modules
            (
                ProjectID,
                ModuleName,
                EstHours,
                ModuleNotes,
                EntityID,
                StartDate,
                EndDate,
                CurrentRate,
                Progress,
                StockID,
                IsActive,
                PriceCategoryID
            )
            SELECT N.IDNew as [NewID],
                   DD.StockDescription,
                   DD.Qty,
                   DD.Comments,
                   MT.EntityID,
                   convert(Varchar, getdate(), 111),
                   convert(Varchar, dateadd(year, 1, getdate()), 111),
                   DD.PriceEx,
                   0,
                   DD.StockID,
                   1,
                   DD.PriceCategoryID
            FROM #DetailTable DD
                LEFT JOIN #MasterTable MT
                    ON DD.DocID = MT.DocID
                       AND (
                               DD.LineID = MT.LineID
                               OR isnull(MT.LineID, 0) = 0
                           )
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.TempDocID is not null
        END

        IF @NewDocumentType in ( 'Ticket' )
        BEGIN
            INSERT INTO Tickets
            (
                UserID,
                EntityID,
                tSubj,
                tMessage,
                ProjectID,
                tStatus,
                ContactID,
                DateCaptured,
                LogByID,
                TicketType,
                ReminderDateTime,
                DateCompleted,
                DivID,
                ClientPO,
                CEDocID,
                Reference,
                DispatchDate,
                isComplete,
                SupplierID,
                LastModifiedBy,
                LastModifiedDate,
                TicketManagerID,
                FromDoc,
                FromDocID
            )
            OUTPUT INSERTED.[TicketID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT TM.UserID,
                   isnull(MT.EntityID, MT.SupplierEntityID),
                   MT.Ref,
                   MT.Notes,
                   MT.ProjectID,
                   TS.LookupID,
                   MT.EntityContactID,
                   getdate(),
                   @CreatedBy,
                   TT.LookupID,
                   MT.DateCreated,
                   GetDate(),
                   MT.DivisionID,
                   MT.Ref,
                   MT.QuoteID,
                   MT.Ref,
                   null,
                   0 as [IsComplete],
                   MT.SupplierEntityID,
                   @CreatedBy,
                   getdate(),
                   TM.UserID,
                   @TriggerDocument,
                   MT.DocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'TicketStatus'
                          AND IsDefault = 1
                ) TS
                    ON TS.IsDefault = 1
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'TicketType'
                          AND IsDefault = 1
                ) TT
                    ON TT.IsDefault = 1
                LEFT JOIN
                (
                    SELECT max(U.USerID) as [UserID],
                           S.Departmentid as [DivID]
                    FROM USERS U
                        LEFT JOIN
                        (SELECT StaffID, IsTicketManager, Departmentid FROM Staff) S
                            ON U.StaffID = S.StaffID
                    WHERE isnull(S.isTicketManager, 0) = 1
                    GROUP BY S.Departmentid
                ) TM
                    ON TM.DivID = MT.DivisionID
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

		IF @NewDocumentType in ( 'Lead' )
        BEGIN
            INSERT INTO LeadDetails
            (
                SalesConsID,
                EntityID,
                LeadName,
                Notes,
                StatusID,
                EntityContactID,
                DateCreated,
                CreatedBy,
                LeadFromID,
                ExpectedCloseDate,
                DivisionID,
				isDeal
            )
            OUTPUT INSERTED.[LeadID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT TM.UserID,
                   isnull(MT.EntityID, MT.SupplierEntityID),
                   MT.Ref,
                   MT.Notes,
                   TS.LookupID,
                   MT.EntityContactID,
                   getdate(),
                   @CreatedBy,
                   TT.LookupID,
                   GetDate(),
                   MT.DivisionID,
				   0
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'LeadStatus'
                          AND IsDefault = 1
                ) TS
                    ON TS.IsDefault = 1
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'LeadFrom'
                          AND IsDefault = 1
                ) TT
                    ON TT.IsDefault = 1
                LEFT JOIN
                (
                    SELECT max(S.StaffID) as [UserID],
                           S.Departmentid as [DivID]
                    FROM Staff S
                    WHERE isnull(S.isSalesConsultant, 0) = 1
                    GROUP BY S.Departmentid
                ) TM
                    ON TM.DivID = MT.DivisionID
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

		IF @NewDocumentType in ( 'Deal' )
        BEGIN
            INSERT INTO LeadDetails
            (
                SalesConsID,
                EntityID,
                LeadName,
                Notes,
                StatusID,
                EntityContactID,
                DateCreated,
                CreatedBy,
                LeadFromID,
                ExpectedCloseDate,
                DivisionID,
				isDeal
            )
            OUTPUT INSERTED.[LeadID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT TM.UserID,
                   isnull(MT.EntityID, MT.SupplierEntityID),
                   MT.Ref,
                   MT.Notes,
                   TS.LookupID,
                   MT.EntityContactID,
                   getdate(),
                   @CreatedBy,
                   TT.LookupID,
                   GetDate(),
                   MT.DivisionID,
				   1
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'DealStatus'
                          AND IsDefault = 1
                ) TS
                    ON TS.IsDefault = 1
                LEFT JOIN
                (
                    SELECT top 1
                        *
                    FROM lookup
                    where class = 'DealFrom'
                          AND IsDefault = 1
                ) TT
                    ON TT.IsDefault = 1
                LEFT JOIN
                (
                    SELECT max(S.StaffID) as [UserID],
                           S.Departmentid as [DivID]
                    FROM Staff S
                    WHERE isnull(S.isSalesConsultant, 0) = 1
                    GROUP BY S.Departmentid
                ) TM
                    ON TM.DivID = MT.DivisionID
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

        IF @NewDocumentType in ( 'Action' )
        BEGIN
            INSERT INTO Activity
            (
                AddedByID,
                Divid,
                DateAdded,
                EntitycontactID,
                Comments,
                DateAction,
                DateNextAction,
                UserID,
                EntityID,
                isComplete,
                ProjectID,
				JobID,
				LeadID,
				DealID
            )
            OUTPUT INSERTED.[ActivityID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   MT.DivisionID,
                   MT.DateCreated,
                   MT.EntityContactID,
                   isnull(MT.BasedOnValue, MT.Notes),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.SalesRepID,
                   MT.EntityID,
                   0,
                   (CASE WHEN @TriggerDocument = 'Project' THEN MT.ProjectID ELSE null END),
				   (CASE WHEN @TriggerDocument = 'Job' THEN MT.ProjectID ELSE null END),
				   (CASE WHEN @TriggerDocument = 'Lead' THEN MT.LeadID ELSE null END),
				   (CASE WHEN @TriggerDocument = 'Deal' THEN MT.LeadID ELSE null END)
            FROM #MasterTable MT
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END


        IF @NewDocumentType in ( 'Opportunity' )
        BEGIN
            INSERT INTO Opportunities
            (
                EntityID,
                DivisionID,
                SalesConsID,
                Product,
                Qty,
                CostPrice,
                SellingPrice,
                Notes
            )
            OUTPUT INSERTED.[OpportunityID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.EntityID,
                   MT.DivisionID,
                   MT.SalesRepID,
                   isnull(MT.BasedOnValue, MT.Ref),
                   1,
                   0,
                   0,
                   MT.Notes
            FROM #MasterTable MT
            WHERE MT.TempDocID = @CurrentDocID

            --Get the existing Master doc
            INSERT INTO @NewIDs
            (
                IDNew,
                IDTemp
            )
            SELECT DM.DocID,
                   @CurrentDocID
            FROM #MasterTable MT
                LEFT JOIN
                (
                    SELECT max([OpportunityID]) as [DocID],
                           EntityID,
                           DivisionID
                    FROM Opportunities
                    GROUP BY EntityID,
                             DivisionID
                ) DM
                    ON MT.EntityID = DM.EntityID
                       AND MT.DivisionID = DM.DivisionID
            WHERE MT.TempDocID = @CurrentDocID
                  AND MT.AddToExisting = 1
                  AND @CurrentDocID NOT IN (
                                               SELECT IDTemp FROM @NewIDs
                                           )

            INSERT INTO OpportunitiesContacts
            (
                OpportunityID,
                ContactID
            )
            SELECT N.IDNew,
                   MT.EntityContactID
            FROM #MasterTable MT
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

        IF @NewDocumentType in ( 'Call Log' )
        BEGIN
            INSERT INTO CallLog
            (
                CallCreatorID,
                CallDate,
                EntityContactID,
                DivID,
                UserID,
                CallDescription,
                Notes,
                CallSubject,
                AdvCall,
                isComplete,
                EndDate,
                [Date],
                ProjectID
            )
            OUTPUT INSERTED.[CallLogID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.EntityContactID,
                   MT.DivisionID,
                   MT.SalesRepID,
                   MT.Notes,
                   null,
                   isnull(MT.BasedOnValue, MT.Ref),
                   1,
                   0,
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   dateAdd(month, isnull(MT.FutureDated, 0), MT.DateCreated),
                   MT.ProjectID
            FROM #MasterTable MT
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

		 IF @NewDocumentType in ( 'Fleet' )
        BEGIN
            INSERT INTO FleetDetails
            (
                CreatedBy,
                DivisionID,
                CreatedDate,
                EntitycontactID,
                FullDescription,
                EntityID
            )
            OUTPUT INSERTED.[fleetID],
                   @CurrentDocID
            INTO @NewIDs
            SELECT MT.CreatedBy,
                   MT.DivisionID,
                   MT.DateCreated,
                   MT.EntityContactID,
                   isnull(MT.BasedOnValue, MT.Notes),
                   MT.EntityID
            FROM #MasterTable MT
            WHERE MT.TempDocID = @CurrentDocID
        -- No line item details so no need to import from #DetailsTable
        END

        /*******************************************************************************************************      
Update the original document.
*******************************************************************************************************/

        SET @NewPKID =
        (
            SELECT Top 1
                N.IDNew
            FROM #MasterTable MT
                LEFT JOIN @NewIDs N
                    ON MT.TempDocID = N.IDTemp
            WHERE MT.TempDocID = @CurrentDocID
        )

        IF @TriggerDocument in ( 'Requisition', 'Expense Claim', 'Purchase', 'Stock Transfer' )
        BEGIN
            UPDATE EXPENDITURE_MASTER
            SET AssetID = @NewPKID
            WHERE DocID IN (
                               SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                           )
                  AND @NewDocumentType in ( 'Asset' )
            UPDATE EXPENDITURE_MASTER
            SET ProjectID = @NewPKID
            WHERE DocID IN (
                               SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                           )
                  AND @NewDocumentType in ( 'Project', 'Job' )
        END
        IF @TriggerDocument in ( 'Sales Order', 'Invoice', 'Credit Note', 'Dispatch Note' )
        BEGIN

            UPDATE DEBTOR_DETAIL
            SET AssetID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Asset' )
            UPDATE DEBTOR_DETAIL
            SET ProjectID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Project', 'Job' )
        END
        IF @TriggerDocument in ( 'Purchase Order', 'Supplier Invoice', 'Supplier Credit Note', 'Goods Received Note' )
        BEGIN
            UPDATE CREDITOR_DETAIL
            SET AssetID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Asset' )
            UPDATE CREDITOR_DETAIL
            SET ProjectID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Project', 'Job' )
        END
        IF @TriggerDocument in ( 'Quote', 'Cost Esitmate Detail', 'B2BSales' )
        BEGIN
            UPDATE COST_ESTIMATE_DETAIL
            SET AssetID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Asset' )
            UPDATE COST_ESTIMATE_DETAIL
            SET ProjectID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Project', 'Job' )
        END
        IF @TriggerDocument in ('Job' )
        BEGIN
            UPDATE JOB_Stock
            SET AssetID = @NewPKID
            WHERE LineID IN (
                                SELECT LineID FROM #MasterTable WHERE TempDocID = @CurrentDocID
                            )
                  AND @NewDocumentType in ( 'Asset' )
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
            SELECT *
            FROM ProjectAsset
            WHERE ProjectID = JS.ProjectID
                  AND AssetID = JS.AssetID
        )

        /*******************************************************************************************************      
Move to the next document
*******************************************************************************************************/
        INSERT INTO DocumentFlowLog
        (
            TriggerDocument,
            TriggerDocID,
            TriggerDocStatus,
            TriggerDate,
            TriggerUserID,
            NewDocument,
            NewDocID
        )
        SELECT @TriggerDocument,
               @TriggerDocID,
               @TriggerStatus,
               getdate(),
               @CreatedBy,
               @NewDocumentType,
               @NewPKID

        SET @CurrentDocID =
        (
            SELECT min(TempDocID)
            FROM #MasterTable
            WHERE TempDocID is not null
                  AND TempDocID > @CurrentDocID
        )
    END

    /*******************************************************************************************************      
Move to the next template
*******************************************************************************************************/
    SET @DocumentFlowID =
    (
        SELECT Min(DocumentFlowID)
        FROM DocumentFlow
        WHERE ISNULL(IsActive,0) = 1 AND TriggerDocument like @TriggerDocument
              AND TriggerStatus like @TriggerStatus
              AND DocumentFlowID > @DocumentFlowID
    )


END

--SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO