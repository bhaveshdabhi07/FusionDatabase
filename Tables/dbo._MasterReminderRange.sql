CREATE TABLE [dbo].[_MasterReminderRange] (
  [ReminderID] [int] IDENTITY,
  [DocID] [int] NULL,
  [DocType] [varchar](50) NULL,
  [ReminderStartDate] [datetime] NULL,
  [ReminderEndDate] [datetime] NULL,
  [ReminderInterval] [varchar](100) NULL,
  PRIMARY KEY CLUSTERED ([ReminderID])
)
ON [PRIMARY]
GO