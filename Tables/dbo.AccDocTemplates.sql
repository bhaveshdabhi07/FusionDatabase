CREATE TABLE [dbo].[AccDocTemplates] (
  [DocTemplateID] [int] IDENTITY NOT FOR REPLICATION,
  [TemplateFileName] [varchar](255) NULL,
  [TemplatePath] [varchar](1000) NULL,
  [DivisionID] [int] NULL,
  [TemplateDescr] [varchar](255) NULL,
  [isActive] [bit] NULL,
  [ProjectID] [int] NULL,
  [TemplateCategoryID] [int] NULL
)
ON [PRIMARY]
GO