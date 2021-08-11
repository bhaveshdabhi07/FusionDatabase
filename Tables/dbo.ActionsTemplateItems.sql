CREATE TABLE [dbo].[ActionsTemplateItems] (
  [ActionTemplateItemID] [int] IDENTITY NOT FOR REPLICATION,
  [ActionTemplateID] [int] NULL,
  [NextActionDate] [datetime] NULL,
  [Comments] [varchar](2500) NULL,
  [PriorityID] [int] NULL,
  [Result] [varchar](2500) NULL,
  [TaskReminderID] [int] NULL,
  [BittypeID] [int] NULL,
  [Dismiss] [tinyint] NULL,
  [Snooze] [tinyint] NULL,
  [SnoozeTime] [datetime] NULL,
  [SetReminder] [tinyint] NULL,
  [DateDays] [int] NULL,
  [DateBeforeAfter] [varchar](50) NULL,
  [DateStartEnd] [varchar](50) NULL,
  [Description] [varchar](2500) NULL,
  [NotifyUserIDs] [varchar](50) NULL
)
ON [PRIMARY]
GO