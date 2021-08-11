CREATE TABLE [dbo].[FieldMapping] (
  [FieldMappingID] [int] IDENTITY NOT FOR REPLICATION,
  [TableID] [int] NULL,
  [DBFieldName] [nvarchar](255) NULL,
  [XLFieldName] [nvarchar](255) NULL,
  [Rank] [int] NULL,
  [IsExportMapping] [bit] NULL,
  CONSTRAINT [PK_FieldMapping] PRIMARY KEY CLUSTERED ([FieldMappingID])
)
ON [PRIMARY]
GO