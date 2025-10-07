CREATE TABLE [dbo].[ConfigurationAuditLog] (
  [ID] [int] IDENTITY,
  [ConfigType] [varchar](100) NULL,
  [RecordID] [int] NULL,
  [ParentID] [int] NULL,
  [Field] [varchar](200) NULL,
  [OldValue] [varchar](5000) NULL,
  [NewValue] [varchar](5000) NULL,
  [UserID] [int] NULL,
  [DateUpdated] [datetime] NULL,
  [LogType] [varchar](10) NULL,
  CONSTRAINT [PK_ConfigurationAuditLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO