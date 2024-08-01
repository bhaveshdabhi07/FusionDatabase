CREATE TABLE [dbo].[IntegrationBulkStorage] (
  [ID] [int] IDENTITY,
  [IntegrationEngineInfoID] [int] NOT NULL,
  [ModuleName] [varchar](50) NOT NULL,
  [ModuleRecordID] [varchar](50) NOT NULL,
  [SubType1] [varchar](50) NULL,
  [JsonValue] [nvarchar](max) NOT NULL,
  CONSTRAINT [PK_IntegrationBulkStorage] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_BulkStorage_Module]
  ON [dbo].[IntegrationBulkStorage] ([IntegrationEngineInfoID], [ModuleName], [ModuleRecordID], [SubType1])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[IntegrationBulkStorage]
  ADD FOREIGN KEY ([IntegrationEngineInfoID]) REFERENCES [dbo].[IntegrationEngineInfo] ([ID])
GO