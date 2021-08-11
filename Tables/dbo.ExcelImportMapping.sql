CREATE TABLE [dbo].[ExcelImportMapping] (
  [Rank] [int] IDENTITY NOT FOR REPLICATION,
  [DBTable] [varchar](50) NULL,
  [DBField] [varchar](50) NOT NULL,
  [Aliases] [varchar](255) NULL,
  CONSTRAINT [PK_ExcelImportMapping] PRIMARY KEY CLUSTERED ([Rank])
)
ON [PRIMARY]
GO