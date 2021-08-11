CREATE TABLE [dbo].[OutCome] (
  [OutcomeID] [int] IDENTITY,
  [OutcomeTitle] [varchar](250) NULL,
  [OutcomeType] [varchar](250) NULL,
  [OutcomeDesc] [varchar](250) NULL,
  [LearnerProgID] [int] NULL,
  CONSTRAINT [PK_OutCome] PRIMARY KEY CLUSTERED ([OutcomeID])
)
ON [PRIMARY]
GO