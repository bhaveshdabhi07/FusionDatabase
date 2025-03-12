CREATE TABLE [dbo].[BatchTimesheet] (
  [BatchTimesheetID] [int] IDENTITY,
  [BatchID] [int] NULL,
  [UniqueGroupID] [bigint] NULL,
  [GroupID] [uniqueidentifier] NULL,
  CONSTRAINT [PK_BatchTimesheet] PRIMARY KEY CLUSTERED ([BatchTimesheetID])
)
ON [PRIMARY]
GO