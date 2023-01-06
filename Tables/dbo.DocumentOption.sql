CREATE TABLE [dbo].[DocumentOption] (
  [DocumentOptionID] [int] IDENTITY,
  [ModuleID] [int] NOT NULL,
  [OptionName] [nvarchar](max) NOT NULL,
  CONSTRAINT [PK_TemplateOption] PRIMARY KEY CLUSTERED ([DocumentOptionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO