CREATE TABLE [dbo].[DataImportConfig] (
  [ImportConfigId] [bigint] IDENTITY,
  [Title] [varchar](150) NULL,
  [Description] [varchar](255) NULL,
  [ImportType] [varchar](20) NULL,
  [TableORSPName] [varchar](80) NULL,
  [Disabled] [bit] NULL,
  [Code] [varchar](10) NULL,
  [TablePrimaryKey] [varchar](50) NULL,
  [PostImportRunView] [varchar](100) NULL,
  [PostImportRunSQL] [text] NULL,
  [DefaultValuesSQL] [text] NULL,
  [DefaultValuesChangePerRow] [bit] NULL,
  CONSTRAINT [PK_DataImportConfig] PRIMARY KEY CLUSTERED ([ImportConfigId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO