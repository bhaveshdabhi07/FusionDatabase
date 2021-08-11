CREATE TABLE [dbo].[PFLearnProgTask] (
  [PFLearnProgTaskID] [int] IDENTITY,
  [SetReminder] [tinyint] NULL,
  [Dismiss] [tinyint] NULL,
  [PercentageID] [int] NULL,
  [userid] [int] NULL,
  [AssignedTo] [int] NULL,
  [PFLearnProgramID] [int] NULL,
  [Description] [varchar](2500) NULL,
  [nextactiondate] [datetime] NULL,
  [comments] [varchar](200) NULL,
  [priorityid] [int] NULL,
  [result] [varchar](2500) NULL,
  [taskreminderid] [int] NULL,
  [bittypeID] [int] NULL,
  [Snooze] [tinyint] NULL,
  [SnoozeTime] [datetime] NULL,
  CONSTRAINT [PK_PFLearnProgTask] PRIMARY KEY CLUSTERED ([PFLearnProgTaskID])
)
ON [PRIMARY]
GO