CREATE TABLE [dbo].[Templates] (
  [TemplateID] [int] IDENTITY,
  [TemplateName] [nvarchar](max) NULL,
  [HtmlTemplate] [nvarchar](max) NULL,
  [ReplaceToken] [nvarchar](max) NULL,
  CONSTRAINT [PK_Templates] PRIMARY KEY CLUSTERED ([TemplateID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO