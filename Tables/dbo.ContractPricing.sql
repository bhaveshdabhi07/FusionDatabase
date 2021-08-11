CREATE TABLE [dbo].[ContractPricing] (
  [ContractPricingID] [int] IDENTITY,
  [Description] [varchar](500) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [MaxHperWeek] [float] NULL
)
ON [PRIMARY]
GO