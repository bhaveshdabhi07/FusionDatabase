CREATE TABLE [dbo].[LearnerHistory] (
  [TrainHistoryID] [int] IDENTITY,
  [CourseCode] [varchar](50) NULL,
  [Course] [varchar](400) NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [LearnerID] [int] NULL,
  [Mark] [float] NULL,
  [PassMark] [float] NULL,
  [Notes] [varchar](400) NULL,
  CONSTRAINT [PK_LearnerHistory] PRIMARY KEY CLUSTERED ([TrainHistoryID])
)
ON [PRIMARY]
GO