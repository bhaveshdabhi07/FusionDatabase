CREATE TABLE [dbo].[ListViewMappingTemplates] (
  [ListViewMappingTemplateID] [int] IDENTITY,
  [FormName] [varchar](100) NULL,
  [LvwName] [varchar](50) NULL,
  [OrderedColumns] [varchar](8000) NULL,
  [UserID] [int] NULL,
  [sFriendlyName] [varchar](100) NULL,
  CONSTRAINT [PK_ListViewMappingTemplates] PRIMARY KEY CLUSTERED ([ListViewMappingTemplateID])
)
ON [PRIMARY]
GO