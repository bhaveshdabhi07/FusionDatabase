CREATE TABLE [dbo].[BatchTimesheet] (
  [BatchTimesheetID] [int] IDENTITY,
  [BatchID] [int] NULL,
  [UniqueGroupID] [bigint] NULL,
  CONSTRAINT [PK_BatchTimesheet] PRIMARY KEY CLUSTERED ([BatchTimesheetID])
)
ON [PRIMARY]
GO