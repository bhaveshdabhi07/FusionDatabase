CREATE TABLE [dbo].[AccStockTakeMaster] (
  [DocID] [bigint] IDENTITY,
  [CounterStaffID] [int] NULL,
  [ConfirmerStaffID] [int] NULL,
  [AdjusterUserID] [int] NULL,
  [OverrideGLCodeID] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [DateCounted] [datetime] NULL,
  [DocStatus] [varchar](20) NULL,
  [Memo] [varchar](8000) NULL,
  [ClientPO] [varchar](500) NULL,
  [DivisionID] [int] NULL,
  [StockTakeName] [varchar](500) NULL,
  [isLinePerItem] [bit] NULL,
  [isVariantDoc] [bit] NULL,
  [Exported] [bit] NULL,
  [ExportedDocNo] [varchar](100) NULL,
  [ReportCategoryID] [int] NULL,
  [OnHold] [bit] NULL,
  CONSTRAINT [PK_AccStockTakeMaster] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccStockTakeMaster]
  ADD CONSTRAINT [FK_AccStockTakeMaster_AdjusterUserID] FOREIGN KEY ([AdjusterUserID]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccStockTakeMaster]
  ADD CONSTRAINT [FK_AccStockTakeMaster_ConfirmerStaffID] FOREIGN KEY ([ConfirmerStaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[AccStockTakeMaster]
  ADD CONSTRAINT [FK_AccStockTakeMaster_CounterStaffID] FOREIGN KEY ([CounterStaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[AccStockTakeMaster]
  ADD CONSTRAINT [FK_AccStockTakeMaster_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccStockTakeMaster]
  ADD CONSTRAINT [FK_AccStockTakeMaster_DivisionID] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO