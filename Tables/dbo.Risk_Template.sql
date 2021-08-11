CREATE TABLE [dbo].[Risk_Template] (
  [RiskTemplateID] [int] IDENTITY,
  [TemplateName] [varchar](500) NULL,
  [Prefix] [varchar](50) NULL,
  CONSTRAINT [PK_Risk_Template] PRIMARY KEY CLUSTERED ([RiskTemplateID])
)
ON [PRIMARY]
GO