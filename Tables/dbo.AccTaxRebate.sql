CREATE TABLE [dbo].[AccTaxRebate] (
  [TaxRebateID] [int] IDENTITY NOT FOR REPLICATION,
  [TaxTemplateID] [int] NULL,
  [RebateDescription] [varchar](100) NULL,
  [RebateValue] [money] NULL,
  [AppliedAfterAge] [int] NULL
)
ON [PRIMARY]
GO