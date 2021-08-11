CREATE TABLE [dbo].[AccTaxThreshold] (
  [TaxThresholdID] [int] IDENTITY,
  [TaxTemplateID] [int] NULL,
  [MinEarnings] [money] NULL,
  [MaxEarnings] [money] NULL,
  [TaxRate] [float] NULL,
  [AppliedAfterValue] [money] NULL,
  [FlatTaxValue] [money] NULL,
  CONSTRAINT [PK_AccTaxThreshold] PRIMARY KEY CLUSTERED ([TaxThresholdID])
)
ON [PRIMARY]
GO