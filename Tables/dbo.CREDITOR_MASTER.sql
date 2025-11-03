CREATE TABLE [dbo].[CREDITOR_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [DocType] [varchar](100) NULL,
  [DocStatus] [varchar](20) NULL,
  [Memo] [varchar](255) NULL,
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
  [DocNo] [bigint] NULL,
  [IsOpeningBalance] [bit] NULL,
  [IsNotAllocated] [bit] NULL,
  [IsReversed] [bit] NULL,
  [BankAccountID] [int] NULL,
  [PrintAltHeader] [bit] NULL,
  [UseEc] [bit] NULL,
  [Period] [int] NULL,
  [RuleID] [int] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](100) NULL,
  [AttentionOf] [int] NULL,
  [CEDocID] [int] NULL,
  [CareOfID] [int] NULL,
  [DeliveryDate] [datetime] NULL,
  [PaymentTypeID] [int] NULL,
  [DeliveryStatus] [varchar](50) NULL,
  [CreditorOther1] [int] NULL,
  [CreditorOther2] [int] NULL,
  [CreditorOther3] [int] NULL,
  [CreditorOther4] [nvarchar](50) NULL,
  [CreditorOther5] [nvarchar](50) NULL,
  [CreditorOther6] [nvarchar](50) NULL,
  [CreditorOther7] [datetime] NULL,
  [CreditorOther8] [datetime] NULL,
  [CreditorOther9] [datetime] NULL,
  [Descr] [char](255) NULL,
  [LastModifiedby] [int] NULL,
  [GRVStatus] [int] NULL,
  [BatchID] [int] NULL,
  [DueDate] [datetime] NULL,
  [IsPrinted] [bit] NULL,
  [StockReturned] [bit] NULL,
  [DriverID] [int] NULL,
  [Archived] [bit] NULL,
  [ReportCatID] [int] NULL,
  [AssetID] [int] NULL,
  [ZoneId] [int] NULL,
  [DeferralDate] [datetime] NULL,
  [CollectionAddressID] [int] NULL,
  [DeliveryAddressID] [int] NULL,
  [OrderTypeID] [int] NULL,
  [OrderTypeID2] [int] NULL,
  CONSTRAINT [PK_CREDITOR_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_Archived]
  ON [dbo].[CREDITOR_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_DivisionID]
  ON [dbo].[CREDITOR_MASTER] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_DocNo]
  ON [dbo].[CREDITOR_MASTER] ([DocNo])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_DocStatus]
  ON [dbo].[CREDITOR_MASTER] ([DocStatus])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_DocType]
  ON [dbo].[CREDITOR_MASTER] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_EntityID]
  ON [dbo].[CREDITOR_MASTER] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_ProjectID]
  ON [dbo].[CREDITOR_MASTER] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CREDITOR_MASTER_SalesRepID]
  ON [dbo].[CREDITOR_MASTER] ([SalesRepID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_ATTENTIONOF] FOREIGN KEY ([AttentionOf]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_CREATEDBY] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_ENTITY] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_OrderTypeID] FOREIGN KEY ([OrderTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_OrderTypeID2] FOREIGN KEY ([OrderTypeID2]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_PAYMENTTYPE] FOREIGN KEY ([PaymentTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_SALESREP] FOREIGN KEY ([SalesRepID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[CREDITOR_MASTER]
  ADD CONSTRAINT [FK_CREDITOR_MASTER_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO