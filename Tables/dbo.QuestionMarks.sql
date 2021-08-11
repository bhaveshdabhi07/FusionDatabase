CREATE TABLE [dbo].[QuestionMarks] (
  [QMarkID] [int] IDENTITY,
  [QuestionareDetailID] [int] NULL,
  [QuestID] [int] NULL,
  [Mark] [int] NULL,
  CONSTRAINT [PK_QuestionMarks] PRIMARY KEY CLUSTERED ([QMarkID])
)
ON [PRIMARY]
GO