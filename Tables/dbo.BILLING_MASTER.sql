CREATE TABLE [dbo].[BILLING_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [DocType] [varchar](20) NULL,
  [DocStatus] [varchar](20) NULL,
  [Memo] [varchar](8000) NULL,
  [PreviousDocID] [int] NULL,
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
  [DocNo] [int] NULL,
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
  [ExportedDoc] [varchar](10) NULL,
  [PipelineID] [int] NULL,
  [AttentionOf] [int] NULL,
  [CEDocID] [int] NULL,
  [TimesheetBatchID] [int] NULL,
  [CareOfID] [int] NULL,
  [NeverExpire] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [OCInterval] [varchar](50) NULL,
  [PaymentTypeID] [int] NULL,
  [isDelBatch] [int] NULL,
  [DueDate] [datetime] NULL,
  [DeliveryStatus] [varchar](50) NULL,
  [DeliveryAddressID] [int] NULL,
  [Descr] [char](255) NULL,
  [EntityDocumentID] [int] NULL,
  [POS] [bit] NULL,
  [other1] [int] NULL,
  [other2] [int] NULL,
  [other3] [int] NULL,
  [other4] [nvarchar](50) NULL,
  [other5] [nvarchar](50) NULL,
  [other6] [nvarchar](50) NULL,
  [Waybill] [varchar](50) NULL,
  [InvoiceTypeID] [bigint] NULL,
  [IsCreditor] [int] NULL,
  [BarcodePath] [varchar](300) NULL,
  [LimitRepeats] [bit] NULL,
  [NoOfRepeats] [int] NULL,
  [FollowUpDate] [datetime] NULL,
  CONSTRAINT [PK_BILLING_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[BILLING_MASTER]
  ADD CONSTRAINT [FK_BILLING_MASTER_DIVISIONID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[BILLING_MASTER]
  ADD CONSTRAINT [FK_BILLING_MASTER_ENTITYID] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[BILLING_MASTER]
  ADD CONSTRAINT [FK_BILLING_MASTER_PROJECTID] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[BILLING_MASTER]
  ADD CONSTRAINT [FK_BILLING_MASTER_SALESREPID] FOREIGN KEY ([SalesRepID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[BILLING_MASTER]
  ADD CONSTRAINT [FK_BILLING_MASTER_TAXTYPEID] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO