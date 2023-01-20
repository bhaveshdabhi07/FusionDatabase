CREATE TABLE [dbo].[DataImportConfigFields] (
  [ImportFieldId] [bigint] IDENTITY,
  [ImportConfigId] [bigint] NULL,
  [FieldName] [varchar](50) NULL,
  [Label] [varchar](150) NULL,
  [IsRequired] [bit] NULL,
  [MatchPattern] [varchar](150) NULL,
  [DataType] [varchar](20) NULL,
  [IsLookup] [bit] NULL,
  [LookupSQL] [text] NULL,
  [LookupType] [varchar](20) NULL,
  [DisplayOrder] [int] NULL,
  CONSTRAINT [PK_DataImportConfigFields] PRIMARY KEY CLUSTERED ([ImportFieldId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[DataImportConfigFields]
  ADD CONSTRAINT [FK_DataImportConfigFields_DataImportConfig] FOREIGN KEY ([ImportConfigId]) REFERENCES [dbo].[DataImportConfig] ([ImportConfigId]) ON DELETE CASCADE ON UPDATE CASCADE
GO