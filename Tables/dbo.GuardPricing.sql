CREATE TABLE [dbo].[GuardPricing] (
  [GuardPricingID] [int] IDENTITY,
  [GradeID] [int] NULL,
  [AreaID] [int] NULL,
  [ContractPricingID] [int] NULL,
  [Monthly] [money] NULL,
  [Hourly] [money] NULL
)
ON [PRIMARY]
GO