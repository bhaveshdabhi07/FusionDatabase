CREATE TABLE [dbo].[RecurringJobDates] (
  [RecurringJobDateID] [int] IDENTITY,
  [RecurringJobID] [int] NULL,
  [RecurringJobDate] [datetime] NULL,
  [NewJobID] [int] NULL,
  PRIMARY KEY CLUSTERED ([RecurringJobDateID])
)
ON [PRIMARY]
GO