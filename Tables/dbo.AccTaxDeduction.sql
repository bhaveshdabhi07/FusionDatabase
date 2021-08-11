CREATE TABLE [dbo].[AccTaxDeduction] (
  [TaxDeductionID] [int] IDENTITY NOT FOR REPLICATION,
  [StockID] [int] NULL,
  [DeductionPerc] [float] NULL,
  [IsPaidByEmployer] [bit] NULL,
  [TaxTemplateID] [int] NULL,
  [MaxValue] [money] NULL,
  [IsSalaryBased] [bit] NULL
)
ON [PRIMARY]
GO