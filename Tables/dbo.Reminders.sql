CREATE TABLE [dbo].[Reminders] (
  [ReminderID] [bigint] IDENTITY,
  [ReminderDate] [datetime] NULL,
  [MinsBeforeRemind] [int] NULL,
  [SnoozeDate] [datetime] NULL,
  [UserID] [int] NULL,
  [CreatedBy] [int] NULL,
  [Subject] [varchar](100) NULL,
  [isDismissed] [bit] NULL,
  [DismissedDate] [datetime] NULL,
  [CreatedFromForm] [varchar](100) NULL,
  [CreatedFromID] [bigint] NULL,
  [RecurringActionID] [int] NULL,
  CONSTRAINT [PK_Reminders] PRIMARY KEY CLUSTERED ([ReminderID])
)
ON [PRIMARY]
GO