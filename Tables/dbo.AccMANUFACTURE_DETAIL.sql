CREATE TABLE [dbo].[AccMANUFACTURE_DETAIL] (
  [LineID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DocID] [bigint] NULL,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](255) NULL,
  [Qty] [float] NULL,
  [Unit] [varchar](255) NULL,
  [ContainerID] [int] NULL,
  [Comments] [varchar](200) NULL,
  [DepartmentID] [varchar](100) NULL,
  [Rank] [int] NULL,
  [CostPriceEx] [money] NULL,
  [PriceEx] [money] NULL,
  [IsWasted] [bit] NULL,
  [OutputID] [bigint] NULL,
  [SupplierID] [int] NULL,
  [RoundUp] [bit] NULL,
  [RoundUpByproductStockID] [int] NULL,
  [StockBatchID] [bigint] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_DETAIL] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO