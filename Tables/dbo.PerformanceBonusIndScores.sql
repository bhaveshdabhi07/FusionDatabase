CREATE TABLE [dbo].[PerformanceBonusIndScores] (
  [IndividualScoreId] [int] IDENTITY,
  [BonusID] [int] NULL,
  [Score] [int] NULL,
  [ScorePerc] [float] NULL,
  [Weight] [float] NULL,
  [PerformanceSectionID] [int] NULL,
  CONSTRAINT [PK_PerformanceBonusIndScores] PRIMARY KEY CLUSTERED ([IndividualScoreId])
)
ON [PRIMARY]
GO