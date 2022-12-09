CREATE TABLE [dbo].[WorkExperianceAnswers] (
  [AnswerID] [int] IDENTITY,
  [QuestionID] [int] NULL,
  [WorkExperianceID] [int] NULL,
  [StaffID] [int] NULL,
  [Answer] [nvarchar](max) NULL,
  CONSTRAINT [PK_WorkExperianceAnswers] PRIMARY KEY CLUSTERED ([AnswerID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO