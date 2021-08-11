CREATE TABLE [dbo].[SubsSelectedMonthsHist] (
  [SubscriptionMonthHistID] [int] IDENTITY,
  [MonthID] [int] NULL,
  [SubscriptionID] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedByID] [int] NULL,
  [SubscriptionHistoryID] [int] NULL,
  CONSTRAINT [PK_SubsSelectedMonthsHist] PRIMARY KEY CLUSTERED ([SubscriptionMonthHistID])
)
ON [PRIMARY]
GO