CREATE TABLE [dbo].[AccMANUFACTURE_OUTPUT] (
  [OutputID] [bigint] IDENTITY,
  [CalcUsing] [varchar](10) NULL,
  [DocID] [bigint] NULL,
  [StockID] [int] NULL,
  [Qty] [float] NULL,
  [SplitQty] [float] NULL,
  [SplitLength] [float] NULL,
  [SellingQty] [float] NULL,
  [ActualQty] [float] NULL,
  [Ratio] [float] NULL,
  [ContainerID] [int] NULL,
  [IsPrimaryOutput] [bit] NULL,
  [Step] [int] NULL,
  [Status] [varchar](200) NULL,
  [ByProductOfID] [bigint] NULL,
  [ToolID] [bigint] NULL,
  [StockIDTrail] [varchar](8000) NULL,
  [QtyPer] [float] NULL,
  [StockBatchID] [bigint] NULL,
  [OriginDocType] [varchar](100) NULL,
  [OriginDocID] [bigint] NULL,
  [OriginLineID] [bigint] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_OUTPUT] PRIMARY KEY CLUSTERED ([OutputID])
)
ON [PRIMARY]
GO