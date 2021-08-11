CREATE TABLE [dbo].[pickinglistImport] (
  [ID] [int] IDENTITY,
  [Level] [varchar](500) NULL,
  [Released] [int] NULL,
  [PickingListRecordID] [int] NULL,
  [PickedByID] [int] NULL,
  [PackedByID] [int] NULL,
  [SalesOrder] [varchar](500) NULL,
  [CreatedDate] [varchar](500) NULL,
  [Date] [varchar](500) NULL,
  [Client] [varchar](500) NULL,
  [Code] [varchar](500) NULL,
  [Description] [varchar](500) NULL,
  [BinLocation] [varchar](500) NULL,
  [QtyToPick] [varchar](500) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO