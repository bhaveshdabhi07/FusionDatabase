CREATE TABLE [dbo].[LeavePeriod] (
  [LeavePeriodID] [int] IDENTITY NOT FOR REPLICATION,
  [LeavePeriod] [nvarchar](255) NULL,
  [Colour] [nchar](10) NULL,
  CONSTRAINT [PK_LeavePeriod] PRIMARY KEY CLUSTERED ([LeavePeriodID])
)
ON [PRIMARY]
GO