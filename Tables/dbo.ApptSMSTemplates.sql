CREATE TABLE [dbo].[ApptSMSTemplates] (
  [SMSTemplateID] [int] IDENTITY NOT FOR REPLICATION,
  [Template] [nvarchar](4000) NULL,
  [Name] [nvarchar](50) NULL,
  CONSTRAINT [PK_ApptSMSTemplates] PRIMARY KEY CLUSTERED ([SMSTemplateID])
)
ON [PRIMARY]
GO