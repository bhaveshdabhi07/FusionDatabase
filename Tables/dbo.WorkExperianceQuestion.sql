CREATE TABLE [dbo].[WorkExperianceQuestion] (
  [QuestionID] [int] IDENTITY,
  [Question] [nvarchar](max) NULL,
  CONSTRAINT [PK_WorkExperianceQuestion] PRIMARY KEY CLUSTERED ([QuestionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO