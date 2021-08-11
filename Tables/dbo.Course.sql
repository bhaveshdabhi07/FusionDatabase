CREATE TABLE [dbo].[Course] (
  [courseID] [int] IDENTITY,
  [Modules] [varchar](255) NULL,
  [Assignments] [varchar](255) NULL,
  [PassMark] [varchar](50) NULL,
  [Tasks] [varchar](255) NULL,
  [Materials] [varchar](255) NULL,
  [course] [varchar](50) NULL,
  [learnerprogid] [int] NULL,
  [description] [varchar](255) NOT NULL,
  [duration] [varchar](50) NULL,
  [NQFLevel] [varchar](50) NULL,
  [SDP] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([courseID])
)
ON [PRIMARY]
GO