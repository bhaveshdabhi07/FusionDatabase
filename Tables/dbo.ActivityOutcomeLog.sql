CREATE TABLE [dbo].[ActivityOutcomeLog] (
  [ActivityOutcomeLogID] [int] IDENTITY,
  [ActivityID] [int] NULL,
  [NewOutcomeID] [int] NULL,
  [OldOutcomeID] [int] NULL,
  [DateChanged] [datetime] NULL,
  [UserID] [int] NULL,
  [DaysInStatus] [int] NULL,
  [ActionBoardFrom] [int] NULL,
  [ActionBoardTo] [int] NULL,
  CONSTRAINT [PK_ActivityOutcomeLog] PRIMARY KEY CLUSTERED ([ActivityOutcomeLogID])
)
ON [PRIMARY]
GO