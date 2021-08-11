CREATE TABLE [dbo].[RecurringJobs] (
  [RecurringJobID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [JobID] [int] NULL,
  [IntervalID] [int] NULL,
  [Frequency] [int] NULL,
  PRIMARY KEY CLUSTERED ([RecurringJobID])
)
ON [PRIMARY]
GO