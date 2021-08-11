CREATE TABLE [dbo].[Tokens] (
  [ID] [int] IDENTITY,
  [Name] [varchar](100) NULL,
  [DocumentTemplateID] [int] NULL,
  [ModuleID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  [FriendlyName] [varchar](5000) NULL,
  CONSTRAINT [PK_Tokens] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO