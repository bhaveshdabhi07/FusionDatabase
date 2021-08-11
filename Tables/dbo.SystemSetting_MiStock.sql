CREATE TABLE [dbo].[SystemSetting_MiStock] (
  [ID] [int] IDENTITY,
  [ModuleName] [varchar](250) NULL,
  [KeyName] [varchar](250) NULL,
  [KeyValue] [bit] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_SystemSetting_MiStock] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO