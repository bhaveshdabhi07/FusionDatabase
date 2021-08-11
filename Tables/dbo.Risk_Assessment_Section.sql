CREATE TABLE [dbo].[Risk_Assessment_Section] (
  [RiskAssessmentSectionID] [bigint] IDENTITY,
  [RiskAssessmentID] [bigint] NULL,
  [SectionName] [varchar](500) NULL,
  [Rank] [int] NULL,
  CONSTRAINT [PK_Risk_Assessment_Section] PRIMARY KEY CLUSTERED ([RiskAssessmentSectionID])
)
ON [PRIMARY]
GO