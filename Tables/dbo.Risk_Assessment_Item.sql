CREATE TABLE [dbo].[Risk_Assessment_Item] (
  [RiskAssessmentItemID] [bigint] IDENTITY,
  [RiskAssessmentCategoryID] [bigint] NULL,
  [ItemPrompt] [varchar](500) NULL,
  [ItemType] [int] NULL,
  [Rank] [int] NULL,
  [CommaSeparatedList] [varchar](8000) NULL,
  [SelectedAnswer] [varchar](100) NULL,
  [Qty] [float] NULL,
  [Price] [float] NULL,
  [Description] [varchar](255) NULL,
  [Model] [varchar](255) NULL,
  [Location] [varchar](255) NULL,
  [AssessmentRegisterID] [int] NULL,
  [AssessmentRegisterTypeID] [int] NULL,
  CONSTRAINT [PK_Risk_Assessment_Item] PRIMARY KEY CLUSTERED ([RiskAssessmentItemID])
)
ON [PRIMARY]
GO