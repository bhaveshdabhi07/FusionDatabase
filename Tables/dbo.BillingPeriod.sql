CREATE TABLE [dbo].[BillingPeriod] (
  [BillingPeriodID] [int] IDENTITY,
  [Month] [varchar](5000) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  CONSTRAINT [PK_BillingPeriod] PRIMARY KEY CLUSTERED ([BillingPeriodID])
)
ON [PRIMARY]
GO