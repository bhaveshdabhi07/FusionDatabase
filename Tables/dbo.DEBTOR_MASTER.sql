CREATE TABLE [dbo].[DEBTOR_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [DocType] [varchar](100) NULL,
  [DocStatus] [varchar](20) NULL,
  [Memo] [varchar](8000) NULL,
  [PreviousDocID] [bigint] NULL,
  [SalesRepID] [int] NULL,
  [ClientPO] [varchar](500) NULL,
  [LastUpdated] [datetime] NULL,
  [ProjectID] [int] NULL,
  [ETA] [datetime] NULL,
  [DivisionID] [int] NULL,
  [Delivery] [bit] NULL,
  [Courier] [int] NULL,
  [Address] [varchar](300) NULL,
  [City] [varchar](50) NULL,
  [Region] [varchar](50) NULL,
  [Country] [varchar](100) NULL,
  [Code] [varchar](10) NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [IsBatchInv] [bit] NULL,
  [DisableRetainer] [bit] NULL,
  [DocNo] [bigint] NULL,
  [IsOpeningBalance] [bit] NULL,
  [IsNotAllocated] [bit] NULL,
  [IsReversed] [bit] NULL,
  [BankAccountID] [int] NULL,
  [PrintAltHeader] [bit] NULL,
  [BatchID] [int] NULL,
  [UseEC] [bit] NULL,
  [Period] [int] NULL,
  [RuleID] [int] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](100) NULL,
  [PipelineID] [int] NULL,
  [AttentionOf] [int] NULL,
  [CEDocID] [int] NULL,
  [TimesheetBatchID] [int] NULL,
  [CareOfID] [int] NULL,
  [PaymentTypeID] [int] NULL,
  [isDelBatch] [int] NULL,
  [DueDate] [datetime] NULL,
  [DeliveryStatus] [varchar](50) NULL,
  [DeliveryAddressID] [int] NULL,
  [Descr] [varchar](255) NULL,
  [EntityDocumentID] [int] NULL,
  [POS] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [OCInterval] [varchar](50) NULL,
  [NeverExpire] [bit] NULL,
  [other1] [int] NULL,
  [other2] [int] NULL,
  [other3] [int] NULL,
  [other4] [nvarchar](50) NULL,
  [other5] [nvarchar](50) NULL,
  [other6] [nvarchar](50) NULL,
  [Waybill] [varchar](50) NULL,
  [InvoiceTypeID] [bigint] NULL,
  [BarcodePath] [varchar](300) NULL,
  [TermCondition] [varchar](max) NULL,
  [isPrinted] [bit] NULL,
  [ClientReceived] [bit] NULL,
  [StockReturned] [bit] NULL,
  [ControllerID] [int] NULL,
  [DriverID] [int] NULL,
  [Archived] [bit] NULL,
  [ModifiedBy] [int] NULL,
  [PODSignature1] [varchar](max) NULL,
  [PODSignature2] [varchar](max) NULL,
  [QLinkExpired] [bit] NULL,
  [ZoneID] [int] NULL,
  [ReportCatID] [int] NULL,
  [TripID] [int] NULL,
  [LiabilityID] [bigint] NULL,
  [RentalID] [int] NULL,
  [CollectionAddressID] [bigint] NULL,
  [OrderForID] [int] NULL,
  [OrderSourceID] [int] NULL,
  [OrderTypeID] [int] NULL,
  [SupplierID] [bigint] NULL,
  [InternalNotes] [varchar](1000) NULL,
  [DoNotOverrideDueDate] [bit] NULL,
  CONSTRAINT [PK_DEBTOR_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_Archived]
  ON [dbo].[DEBTOR_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_DivisionID]
  ON [dbo].[DEBTOR_MASTER] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_DocNo]
  ON [dbo].[DEBTOR_MASTER] ([DocNo] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_DocStatus]
  ON [dbo].[DEBTOR_MASTER] ([DocStatus])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_DocType]
  ON [dbo].[DEBTOR_MASTER] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_EntityID]
  ON [dbo].[DEBTOR_MASTER] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DEBTOR_MASTER_ProjectID]
  ON [dbo].[DEBTOR_MASTER] ([Region])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_ATTENTIONOF] FOREIGN KEY ([AttentionOf]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_CREATEDBY] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_ENTITY] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_ENTITYDOCUMENT] FOREIGN KEY ([EntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_PAYMENTTYPE] FOREIGN KEY ([PaymentTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_SALESREP] FOREIGN KEY ([SalesRepID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[DEBTOR_MASTER]
  ADD CONSTRAINT [FK_DEBTOR_MASTER_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO