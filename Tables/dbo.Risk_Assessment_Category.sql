CREATE TABLE [dbo].[Risk_Assessment_Category] (
  [RiskAssessmentCategoryID] [bigint] IDENTITY,
  [RiskAssessmentSectionID] [bigint] NULL,
  [CategoryName] [varchar](500) NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_Risk_Assessment_Category] PRIMARY KEY CLUSTERED ([RiskAssessmentCategoryID])
)
ON [PRIMARY]
GO