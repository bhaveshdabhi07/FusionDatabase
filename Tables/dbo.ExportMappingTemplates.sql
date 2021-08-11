CREATE TABLE [dbo].[ExportMappingTemplates] (
  [ExportMappingTemplatesID] [int] IDENTITY,
  [FormName] [varchar](100) NULL,
  [LvwName] [varchar](50) NULL,
  [OrderedColumns] [varchar](8000) NULL,
  [UserID] [int] NULL
)
ON [PRIMARY]
GO