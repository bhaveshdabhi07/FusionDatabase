CREATE TABLE [dbo].[AccStockBrochure] (
  [BrochureID] [int] IDENTITY,
  [FileName] [varchar](50) NULL,
  [BrochurePath] [varchar](500) NULL,
  [StockID] [int] NULL,
  CONSTRAINT [PK_AccStockBrochure] PRIMARY KEY CLUSTERED ([BrochureID])
)
ON [PRIMARY]
GO