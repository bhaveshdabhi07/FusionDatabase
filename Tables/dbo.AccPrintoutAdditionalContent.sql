CREATE TABLE [dbo].[AccPrintoutAdditionalContent] (
  [ID] [int] IDENTITY,
  [ssql] [varchar](max) NULL,
  [TemplateID] [int] NULL,
  [Contentrank] [int] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO