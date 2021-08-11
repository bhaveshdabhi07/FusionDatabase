CREATE TABLE [dbo].[Risk_Template_Category] (
  [RiskTemplateCategoryID] [int] IDENTITY,
  [RiskTemplateSectionID] [int] NULL,
  [CategoryName] [varchar](500) NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_Risk_Template_Category] PRIMARY KEY CLUSTERED ([RiskTemplateCategoryID])
)
ON [PRIMARY]
GO