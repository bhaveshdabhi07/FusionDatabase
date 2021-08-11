CREATE TABLE [dbo].[AccSTOCK_SPLIT_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [int] NULL,
  [StockID] [int] NULL,
  [ContainerID] [int] NULL,
  [Length] [float] NULL,
  [Qty] [float] NULL,
  [IsInput] [bit] NULL,
  [OutputOfLineID] [bigint] NULL
)
ON [PRIMARY]
GO