CREATE TABLE [dbo].[ReviewQuestionConfiguration] (
  [ConfigID] [int] IDENTITY,
  [EnableRatings] [bit] NULL,
  [EnableComment1] [bit] NULL,
  [EnableComment2] [bit] NULL,
  [Comment1Label] [varchar](5000) NULL,
  [Comment2Label] [varchar](5000) NULL,
  [ReviewDetailID] [int] NULL,
  [AnswerType] [varchar](100) NULL,
  [AnswerValue] [nvarchar](max) NULL,
  [Comment1Required] [bit] NULL,
  [Comment2Required] [bit] NULL,
  [CorrectAnswer] [nvarchar](max) NULL,
  [QuestionRating] [nvarchar](max) NULL,
  CONSTRAINT [PK_ReviewQuestionConfiguration] PRIMARY KEY CLUSTERED ([ConfigID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO