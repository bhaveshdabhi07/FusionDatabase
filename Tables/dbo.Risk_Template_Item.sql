CREATE TABLE [dbo].[Risk_Template_Item] (
  [RiskTemplateItemID] [int] IDENTITY,
  [RiskTemplateCategoryID] [int] NULL,
  [ItemPrompt] [varchar](500) NULL,
  [ItemType] [int] NULL,
  [Rank] [int] NULL,
  [CommaSeparatedList] [varchar](8000) NULL,
  [AssessmentRegisterTypeID] [int] NULL,
  CONSTRAINT [PK_Risk_Template_Item] PRIMARY KEY CLUSTERED ([RiskTemplateItemID])
)
ON [PRIMARY]
GO