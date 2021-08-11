CREATE TABLE [dbo].[AccMANUFACTURE] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [RaisedByDocID] [int] NULL,
  [RaisedByDocType] [varchar](50) NULL,
  [CreatedBy] [int] NULL,
  [CompletedBy] [int] NULL,
  [StockID] [int] NULL,
  [Qty] [float] NULL,
  [ActualQty] [float] NULL,
  [ExpectedQty] [float] NULL,
  [ManufacturingTime] [float] NULL,
  [DateCompleted] [datetime] NULL,
  [Completed] [bit] NULL,
  [DateManufactured] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [DivisionID] [int] NULL,
  [ContainerID] [int] NULL,
  [Demanufactured] [bit] NULL,
  [EntityID] [int] NULL,
  [UseEC] [bit] NULL,
  [Notes] [varchar](1000) NULL,
  [ProjectID] [int] NULL,
  [IsComplete] [bit] NULL,
  [ProductType] [bigint] NULL,
  [Ratio] [float] NULL,
  [ExtJobNo] [varchar](50) NULL,
  [jobnum] [varchar](50) NULL,
  [ManufType] [int] NULL,
  [CustomerDueDate] [datetime] NULL,
  [OverallStatus] [int] NULL,
  [ReleaseDate] [datetime] NULL,
  [IsSplitManufacturing] [bit] NULL,
  [Archived] [bit] NULL,
  CONSTRAINT [PK_AccMANUFACTURE] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_AccMANUFACTURE_Archived]
  ON [dbo].[AccMANUFACTURE] ([Archived])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccMANUFACTURE]
  ADD CONSTRAINT [FK_AccMANUFACTURE_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO