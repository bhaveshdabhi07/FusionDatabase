CREATE TABLE [dbo].[QuestionDetails] (
  [QuestID] [int] IDENTITY,
  [QuestionareID] [int] NULL,
  [Question] [varchar](300) NULL,
  [Minimum] [int] NULL,
  [Maximum] [int] NULL,
  [CourseTrainer] [varchar](50) NULL,
  CONSTRAINT [PK_QuestionDetails] PRIMARY KEY CLUSTERED ([QuestID])
)
ON [PRIMARY]
GO