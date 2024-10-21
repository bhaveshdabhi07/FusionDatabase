CREATE TABLE [dbo].[AccMANUFACTURE_MATERIALS] (
  [LineID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](500) NULL,
  [StockDescription] [varchar](6000) NULL,
  [Comments] [varchar](6000) NULL,
  [Qty] [float] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [FromContainerID] [int] NULL,
  [ToContainerID] [int] NULL,
  [ComponentOfLineID] [bigint] NULL,
  [OriginDocType] [varchar](500) NULL,
  [OriginDocID] [bigint] NULL,
  [OriginLineID] [bigint] NULL,
  [OriginDocNo] [bigint] NULL,
  [isByproduct] [bit] NULL,
  [isWasted] [bit] NULL,
  [Ranking] [int] NULL,
  [StockBatchID] [bigint] NULL,
  [RoundUp] [bit] NULL,
  [SplitWidth] [float] NULL,
  [SplitHeight] [float] NULL,
  [WastagePerc] [float] NULL,
  [QtyForRepair] [float] NULL,
  [OriginalQty] [float] NULL,
  [Additional1] [varchar](500) NULL,
  [Additional2] [varchar](500) NULL,
  [Additional3] [varchar](500) NULL,
  [Additional4] [varchar](500) NULL,
  [Additional7] [varchar](500) NULL,
  [Additional8] [varchar](500) NULL,
  [Additional9] [int] NULL,
  [Additional10] [int] NULL,
  [SerialNo] [varchar](255) NULL,
  [ManufacturerID] [int] NULL,
  [ResourceSource] [int] NULL,
  [RepairsCompleted] [bit] NULL,
  [InvoiceLineID] [bigint] NULL,
  [LabourCost] [float] NULL,
  [ResolutionStatusID] [int] NULL,
  [SupplierCreditNoteLineID] [bigint] NULL,
  [SalesOrderLineID] [bigint] NULL,
  [Additional5] [int] NULL,
  [Additional6] [int] NULL,
  [Additional11] [datetime] NULL,
  [Additional12] [datetime] NULL,
  [IsInternalRepair] [bit] NULL,
  [SupplierID] [int] NULL,
  [InActive] [bit] NULL,
  [IsShipToCustomer] [bit] NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [AccStock_DepID] [int] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_MATERIALS] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccMANUFACTURE_MATERIALS]
  ADD CONSTRAINT [FK_AccMANUFACTURE_MATERIALS_AccMANUFACTURE] FOREIGN KEY ([DocID]) REFERENCES [dbo].[AccMANUFACTURE] ([DocID])
GO

ALTER TABLE [dbo].[AccMANUFACTURE_MATERIALS]
  ADD CONSTRAINT [FK_AccMANUFACTURE_MATERIALS_AccStock] FOREIGN KEY ([StockID]) REFERENCES [dbo].[AccStock] ([StockID])
GO

ALTER TABLE [dbo].[AccMANUFACTURE_MATERIALS]
  ADD CONSTRAINT [FK_AccMANUFACTURE_MATERIALS_Users] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO