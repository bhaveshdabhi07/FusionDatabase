CREATE TABLE [dbo].[COST_ESTIMATE_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [EntityID] [int] NULL,
  [DocStatus] [varchar](50) NULL,
  [Memo] [varchar](8000) NULL,
  [LastUpdated] [datetime] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ROE] [float] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [UseEC] [bit] NULL,
  [ClientPO] [varchar](500) NULL,
  [DivisionID] [int] NULL,
  [Currency] [varchar](50) NULL,
  [Descr] [nvarchar](max) NULL,
  [AutoAdjust] [bit] NULL,
  [RevisedToDoc] [int] NULL,
  [Revision] [int] NULL,
  [SalesRepID] [int] NULL,
  [PipelineID] [int] NULL,
  [AttentionOf] [int] NULL,
  [PreviousDocID] [int] NULL,
  [Period] [int] NULL,
  [ProjectID] [int] NULL,
  [Exported] [bit] NULL,
  [ExportedDoc] [varchar](100) NULL,
  [PipelineStatus] [int] NULL,
  [PipelineProbability] [int] NULL,
  [PipelineReasonID] [int] NULL,
  [PipelineLastDate] [datetime] NULL,
  [PipelineNextDate] [datetime] NULL,
  [PipelineLeadFromId] [int] NULL,
  [DateRevised] [datetime] NULL,
  [ContractPricingID] [int] NULL,
  [expectedOrder] [datetime] NULL,
  [accCostOther1] [int] NULL,
  [accCostOther2] [int] NULL,
  [accCostOther3] [int] NULL,
  [accCostOther4] [nvarchar](4000) NULL,
  [accCostOther5] [nvarchar](100) NULL,
  [accCostOther6] [nvarchar](100) NULL,
  [QuoteAccepted] [varchar](255) NULL,
  [OrderNumber] [varchar](255) NULL,
  [FullName] [varchar](255) NULL,
  [SignOffDate] [datetime] NULL,
  [Signature] [image] NULL,
  [IsApproved] [bit] NULL,
  [Designation] [varchar](255) NULL,
  [Fnumber] [varchar](255) NULL,
  [LeadID] [bigint] NULL,
  [TermCondition] [varchar](max) NULL,
  [Address] [varchar](300) NULL,
  [City] [varchar](50) NULL,
  [Region] [varchar](50) NULL,
  [Country] [varchar](100) NULL,
  [Code] [varchar](10) NULL,
  [QuoteType] [int] NULL,
  [MasterAssetID] [int] NULL,
  [ETA] [datetime] NULL,
  [Delivery] [bit] NULL,
  [DeliveryDate] [date] NULL,
  [DeliveryAddress] [varchar](max) NULL,
  [Courier] [int] NULL,
  [IsPrinted] [bit] NULL,
  [DriverID] [int] NULL,
  [QLinkExpired] [bit] NULL,
  [Archived] [bit] NULL,
  [B2BDealerClientID] [int] NULL,
  [B2BDealerContactID] [int] NULL,
  [ModifiedBy] [int] NULL,
  [ScopeOfWork] [nvarchar](max) NULL,
  [ValueAddRepID] [int] NULL,
  [TeleSalesRepID] [int] NULL,
  [SolutionRepID] [int] NULL,
  [QuoteForID] [int] NULL,
  [QuoteSourceID] [int] NULL,
  [OrderTypeID] [int] NULL,
  [RejectReasonID] [int] NULL,
  [ExportedOrderStatus] [varchar](500) NULL,
  [OrderTypeID2] [int] NULL,
  [ZoneID] [int] NULL,
  [IsQlinkEdit] [bit] NULL,
  [TicketID] [int] NULL,
  [CollectionAddressID] [int] NULL,
  [DeliveryAddressID] [int] NULL,
  CONSTRAINT [PK_COST_ESTIMATE_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_MASTER_Archived]
  ON [dbo].[COST_ESTIMATE_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_MASTER_DivisionID]
  ON [dbo].[COST_ESTIMATE_MASTER] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_MASTER_DocStatus]
  ON [dbo].[COST_ESTIMATE_MASTER] ([DocStatus])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_MASTER_EntityID]
  ON [dbo].[COST_ESTIMATE_MASTER] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_COST_ESTIMATE_MASTER_ProjectID]
  ON [dbo].[COST_ESTIMATE_MASTER] ([ProjectID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_ATTENTIONOF] FOREIGN KEY ([AttentionOf]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_CREATEDBY] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_ENTITY] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_PIPELINEREASON] FOREIGN KEY ([PipelineReasonID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_PROJECT] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_SALESREP] FOREIGN KEY ([SalesRepID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_TAXTYPE] FOREIGN KEY ([TaxTypeID]) REFERENCES [dbo].[AccTaxType] ([TaxTypeID])
GO

ALTER TABLE [dbo].[COST_ESTIMATE_MASTER]
  ADD CONSTRAINT [FK_COST_ESTIMATE_MASTER_Tickets] FOREIGN KEY ([TicketID]) REFERENCES [dbo].[Tickets] ([ticketID])
GO