CREATE TABLE [dbo].[OutcomeQual2] (
  [OutcomeID] [int] IDENTITY,
  [OutcomeTitle] [varchar](250) NULL,
  [OutcomeType] [varchar](250) NULL,
  [OutcomeDesc] [varchar](250) NULL,
  [Qualificationid] [int] NULL,
  CONSTRAINT [PK_OutcomeQual2] PRIMARY KEY CLUSTERED ([OutcomeID])
)
ON [PRIMARY]
GO