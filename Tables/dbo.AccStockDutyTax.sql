CREATE TABLE [dbo].[AccStockDutyTax] (
  [StockDutyTaxID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [DutyTaxID] [bigint] NULL,
  CONSTRAINT [PK_AccStockDutyTax] PRIMARY KEY CLUSTERED ([StockDutyTaxID])
)
ON [PRIMARY]
GO