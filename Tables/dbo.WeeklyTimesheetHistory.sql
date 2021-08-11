CREATE TABLE [dbo].[WeeklyTimesheetHistory] (
  [EmailID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Week] [int] NULL,
  [Month] [int] NULL,
  [IsTeamLeader] [bit] NULL,
  CONSTRAINT [PK_WeeklyTimesheetHistory] PRIMARY KEY CLUSTERED ([EmailID])
)
ON [PRIMARY]
GO