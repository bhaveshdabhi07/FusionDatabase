CREATE TABLE [dbo].[ReminderSMSTemplates] (
  [ReminderSMSTemplateID] [int] IDENTITY NOT FOR REPLICATION,
  [Template] [nvarchar](4000) NULL,
  [Name] [nvarchar](50) NULL,
  [Enabled] [int] NULL,
  CONSTRAINT [PK_ReminderSMSTemplates] PRIMARY KEY CLUSTERED ([ReminderSMSTemplateID])
)
ON [PRIMARY]
GO