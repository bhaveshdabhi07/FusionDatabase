CREATE TABLE [dbo].[ReminderEmailTemplates] (
  [ReminderEmailTemplateID] [int] IDENTITY NOT FOR REPLICATION,
  [Template] [nvarchar](4000) NULL,
  [Name] [nvarchar](50) NULL,
  [Enabled] [int] NULL,
  CONSTRAINT [PK_ReminderEmailTemplates] PRIMARY KEY CLUSTERED ([ReminderEmailTemplateID])
)
ON [PRIMARY]
GO