CREATE TABLE [dbo].[Risk_Template_Section] (
  [RiskTemplateSectionID] [int] IDENTITY,
  [RiskTemplateID] [int] NULL,
  [SectionName] [varchar](500) NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_Risk_Template_Section] PRIMARY KEY CLUSTERED ([RiskTemplateSectionID])
)
ON [PRIMARY]
GO