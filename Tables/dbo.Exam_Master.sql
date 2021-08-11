CREATE TABLE [dbo].[Exam_Master] (
  [ExamID] [int] IDENTITY,
  [ExamDescription] [varchar](500) NULL,
  [ExamTypeID] [int] NULL,
  [ExamTemplate] [varchar](255) NULL,
  [DateCreated] [datetime] NULL
)
ON [PRIMARY]
GO