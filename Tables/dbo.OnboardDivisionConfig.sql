CREATE TABLE [dbo].[OnboardDivisionConfig] (
  [ID] [int] IDENTITY,
  [DivisionID] [int] NOT NULL,
  [UserLevelID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO