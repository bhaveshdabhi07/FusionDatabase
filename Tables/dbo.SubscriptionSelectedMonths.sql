CREATE TABLE [dbo].[SubscriptionSelectedMonths] (
  [SubscriptionMonthID] [int] IDENTITY,
  [MonthID] [int] NULL,
  [SubscriptionID] [int] NULL,
  CONSTRAINT [PK_SubscriptionSelectedMonths] PRIMARY KEY CLUSTERED ([SubscriptionMonthID])
)
ON [PRIMARY]
GO