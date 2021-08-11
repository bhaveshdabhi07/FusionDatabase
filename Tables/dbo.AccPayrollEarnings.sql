CREATE TABLE [dbo].[AccPayrollEarnings] (
  [EarningID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [StockID] [int] NULL,
  [Amount] [money] NULL,
  [TaxablePercentage] [float] NULL,
  [TaxableValue] [money] NULL,
  [ProjectID] [int] NULL,
  [IsBenefit] [bit] NULL,
  [IsBonus] [bit] NULL,
  [Exclude] [bit] NULL,
  CONSTRAINT [PK_AccPayrollEarnings] PRIMARY KEY CLUSTERED ([EarningID])
)
ON [PRIMARY]
GO