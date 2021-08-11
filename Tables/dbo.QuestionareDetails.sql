CREATE TABLE [dbo].[QuestionareDetails] (
  [QuestionareDetailID] [int] IDENTITY,
  [CourseScheduleID] [int] NULL,
  [EntityID] [int] NULL,
  [LearnerID] [int] NULL,
  [QuestionareID] [int] NULL,
  [Date] [datetime] NULL,
  CONSTRAINT [PK_QuestionareDetails] PRIMARY KEY CLUSTERED ([QuestionareDetailID])
)
ON [PRIMARY]
GO