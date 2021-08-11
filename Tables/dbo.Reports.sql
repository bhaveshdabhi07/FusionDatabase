CREATE TABLE [dbo].[Reports] (
  [ReportsID] [int] IDENTITY,
  [LearnerID] [int] NULL,
  [CourseID] [int] NULL,
  CONSTRAINT [PK_Reports] PRIMARY KEY CLUSTERED ([ReportsID])
)
ON [PRIMARY]
GO