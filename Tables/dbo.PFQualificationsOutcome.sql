CREATE TABLE [dbo].[PFQualificationsOutcome] (
  [OutcomeID] [int] IDENTITY,
  [SAQAQualID] [varchar](250) NULL,
  [QualTitle] [varchar](250) NULL,
  [NQFLevel] [varchar](250) NULL,
  [LearnerprogID] [int] NULL,
  [QualificationID] [int] NULL,
  CONSTRAINT [PK_PFQualificationsOutcome] PRIMARY KEY CLUSTERED ([OutcomeID])
)
ON [PRIMARY]
GO