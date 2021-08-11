CREATE TABLE [dbo].[ExcelImportTables] (
  [ExcelImportTableID] [int] IDENTITY NOT FOR REPLICATION,
  [TableID] [int] NULL,
  [TableName] [varchar](50) NULL,
  [FriendlyName] [varchar](50) NULL,
  [LinkedTable] [varchar](50) NULL,
  CONSTRAINT [PK_ExcelImportTables] PRIMARY KEY CLUSTERED ([ExcelImportTableID])
)
ON [PRIMARY]
GO