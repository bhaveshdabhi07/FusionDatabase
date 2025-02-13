CREATE TABLE [dbo].[BatchTimesheet] (
  [BatchTimesheetID] [int] IDENTITY,
  [BatchID] [int] NULL,
  [UniqueGroupID] [uniqueidentifier] NULL,
  CONSTRAINT [PK_BatchTimesheet] PRIMARY KEY CLUSTERED ([BatchTimesheetID])
)
ON [PRIMARY]
GO