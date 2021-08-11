CREATE TABLE [dbo].[_TempLineUpdate] (
  [TempLineUpdateID] [int] IDENTITY,
  [DocID] [bigint] NULL,
  [LineID] [bigint] NULL,
  [StockCode] [varchar](max) NULL,
  [StockDescription] [varchar](max) NULL,
  [qty] [float] NULL,
  [PriceEx] [float] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO