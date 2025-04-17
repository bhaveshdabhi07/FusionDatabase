CREATE TABLE [dbo].[EXPENDITURE_MASTER] (
  [DocID] [bigint] IDENTITY,
  [DocNo] [bigint] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [LastUpdated] [datetime] NULL,
  [DocType] [varchar](50) NULL,
  [DocStatus] [varchar](50) NULL,
  [ClientPO] [varchar](500) NULL,
  [Memo] [varchar](2000) NULL,
  [PreviousDocID] [bigint] NULL,
  [ClientID] [int] NULL,
  [SupplierID] [int] NULL,
  [SupplierName] [varchar](500) NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [Qty] [float] NULL,
  [Length] [float] NULL,
  [SerialNumber] [varchar](100) NULL,
  [PriceCategoryID] [int] NULL,
  [CostPriceEx] [float] NULL,
  [PriceEx] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [FromContainerID] [int] NULL,
  [ToContainerID] [int] NULL,
  [DivisionID] [int] NULL,
  [ProjectID] [int] NULL,
  [AssetID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [ProcessedBy] [int] NULL,
  [BankAccountID] [int] NULL,
  [PODocID] [bigint] NULL,
  [setreminder] [bit] NULL,
  [ReminderDate] [datetime] NULL,
  [OverrideGLCodeID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [EntityContactID] [int] NULL,
  [Comments] [varchar](2000) NULL,
  [ActualClaimDate] [datetime] NULL,
  [DocumentName] [varchar](100) NULL,
  [BillingStatus] [varchar](50) NULL,
  [IsSent] [bit] NULL,
  [Signature] [image] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](10) NULL,
  [IsReply] [bit] NULL,
  [JobDepartmentID] [int] NULL,
  [ApprComments] [nvarchar](4000) NULL,
  [Claims_Urgent] [bit] NULL,
  [IsBatched] [bit] NULL,
  [Appr1] [int] NULL,
  [Appr2] [int] NULL,
  [Appr3] [int] NULL,
  [isAppr1] [bit] NULL,
  [isAppr2] [bit] NULL,
  [isAppr3] [bit] NULL,
  [isApproved] [bit] NULL,
  [BillingStatusID] [int] NULL,
  [BillingIsComplete] [bit] NULL,
  [BillingLineID] [bigint] NULL,
  [BillingDate] [datetime] NULL,
  [SplitWidth] [float] NULL,
  [SplitHeight] [float] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [DriverID] [bigint] NULL,
  [MigratedStockID] [bigint] NULL,
  [CostPriceExFromCustoms] [float] NULL,
  [ShippingDocID] [bigint] NULL,
  [LandedWeight] [float] NULL,
  [ShippingContainerID] [bigint] NULL,
  [PageNum] [int] NULL,
  [LineNum] [int] NULL,
  [ClearingAgentID] [int] NULL,
  [ProcedureID] [int] NULL,
  [DutyInvoiceDocID] [bigint] NULL,
  [ExpenditureManifestID] [bigint] NULL,
  [isPayrollComplete] [bit] NULL,
  [IsPrinted] [bit] NULL,
  [Workcode] [int] NULL,
  [TaskID] [int] NULL,
  [SubTaskID] [int] NULL,
  [Archived] [bit] NULL,
  [ReferenceID] [int] NULL,
  [isAccepted] [bit] NULL,
  [isRejected] [bit] NULL,
  [AcceptedBy] [int] NULL,
  [AcceptDate] [datetime] NULL,
  [IsLoanUnit] [bit] NULL,
  [UOM] [int] NULL,
  [StockGroupID] [int] NULL,
  [BinFrom] [int] NULL,
  [BinTo] [int] NULL,
  [TempID] [int] NULL,
  [ExpenditureReasonID] [int] NULL,
  [AddStaffID] [int] NULL,
  CONSTRAINT [PK_AccExpenditure] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_Archived]
  ON [dbo].[EXPENDITURE_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_AssetID]
  ON [dbo].[EXPENDITURE_MASTER] ([AssetID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_BankAccountID]
  ON [dbo].[EXPENDITURE_MASTER] ([BankAccountID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_ClientID]
  ON [dbo].[EXPENDITURE_MASTER] ([ClientID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_DivisionID]
  ON [dbo].[EXPENDITURE_MASTER] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_DocNo]
  ON [dbo].[EXPENDITURE_MASTER] ([DocNo] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_DocStatus]
  ON [dbo].[EXPENDITURE_MASTER] ([DocStatus])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_DocType]
  ON [dbo].[EXPENDITURE_MASTER] ([DocType])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_FromContainerID]
  ON [dbo].[EXPENDITURE_MASTER] ([FromContainerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_JobDepartmentID]
  ON [dbo].[EXPENDITURE_MASTER] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_ProjectID]
  ON [dbo].[EXPENDITURE_MASTER] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_ReportCategoryID]
  ON [dbo].[EXPENDITURE_MASTER] ([ReportCategoryID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_StockCode]
  ON [dbo].[EXPENDITURE_MASTER] ([StockCode])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_StockID]
  ON [dbo].[EXPENDITURE_MASTER] ([StockID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_SupplierID]
  ON [dbo].[EXPENDITURE_MASTER] ([SupplierID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_TaxTypeID]
  ON [dbo].[EXPENDITURE_MASTER] ([TaxTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EXPENDITURE_MASTER_ToContainerID]
  ON [dbo].[EXPENDITURE_MASTER] ([ToContainerID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EM_Staff] FOREIGN KEY ([AddStaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_ASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_BANKACCOUNT] FOREIGN KEY ([BankAccountID]) REFERENCES [dbo].[AccBankAccount] ([BankAccountID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_ClearingAgentID] FOREIGN KEY ([ClearingAgentID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_CLIENT] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_CREATEDBY] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_DIVISION] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_FROMCONTAINER] FOREIGN KEY ([FromContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_GLCODE] FOREIGN KEY ([OverrideGLCodeID]) REFERENCES [dbo].[AccGLCode] ([GLCodeID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_JOBDEPARTMENT] FOREIGN KEY ([JobDepartmentID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_PRICECATEGORY] FOREIGN KEY ([PriceCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_PROCESSEDBY] FOREIGN KEY ([ProcessedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_REPORTCATEGORY] FOREIGN KEY ([ReportCategoryID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_SUPPLIER] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FK_EXPENDITURE_MASTER_TOCONTAINER] FOREIGN KEY ([ToContainerID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FKEMBinFrom] FOREIGN KEY ([BinFrom]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[EXPENDITURE_MASTER]
  ADD CONSTRAINT [FKEMBinTo] FOREIGN KEY ([BinTo]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO