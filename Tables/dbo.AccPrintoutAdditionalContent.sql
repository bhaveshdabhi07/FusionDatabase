CREATE TABLE [dbo].[AccPrintoutAdditionalContent] (
  [ID] [int] IDENTITY,
  [ssql] [varchar](max) NULL,
  [TemplateID] [int] NULL,
  [Contentrank] [int] NULL,
  [Header] [bit] NULL DEFAULT (0),
  [Footer] [bit] NULL DEFAULT (0),
  [Checklist] [bit] NULL DEFAULT (0)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO