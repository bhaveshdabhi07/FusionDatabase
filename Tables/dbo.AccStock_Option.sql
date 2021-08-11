CREATE TABLE [dbo].[AccStock_Option] (
  [StockOptionID] [int] IDENTITY,
  [PriStockID] [int] NULL,
  [DepStockID] [int] NULL,
  [CreditorOnly] [bit] NULL,
  [IsAlternative] [bit] NULL,
  [DoNotAutoAdd] [bit] NULL,
  CONSTRAINT [PK_AccStock_Option] PRIMARY KEY CLUSTERED ([StockOptionID])
)
ON [PRIMARY]
GO