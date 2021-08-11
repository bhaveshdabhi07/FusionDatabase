CREATE TABLE [dbo].[AccStockKeyword] (
  [StockKeywordID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [Keyword] [varchar](500) NULL,
  CONSTRAINT [PK_AccStockKeyword] PRIMARY KEY CLUSTERED ([StockKeywordID])
)
ON [PRIMARY]
GO