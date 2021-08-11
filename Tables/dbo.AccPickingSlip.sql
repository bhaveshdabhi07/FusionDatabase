CREATE TABLE [dbo].[AccPickingSlip] (
  [PickingLineID] [int] IDENTITY,
  [DocType] [varchar](150) NULL,
  [DocID] [int] NULL,
  [LineID] [int] NULL,
  [StockID] [int] NULL,
  [StockCode] [varchar](150) NULL,
  [StockDescription] [varchar](150) NULL,
  [QtyToPick] [int] NULL,
  [QtyPicked] [int] NULL,
  [EntityID] [int] NULL,
  [PickingDate] [datetime] NULL,
  [DocNo] [int] NULL,
  [RefNo] [varchar](500) NULL,
  CONSTRAINT [PK_accPickingSlip] PRIMARY KEY CLUSTERED ([PickingLineID])
)
ON [PRIMARY]
GO