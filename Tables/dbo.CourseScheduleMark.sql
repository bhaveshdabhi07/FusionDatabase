CREATE TABLE [dbo].[CourseScheduleMark] (
  [CourseScheduleMarkID] [int] IDENTITY,
  [CourseScheduleEnrolementID] [int] NULL,
  [PFAssignmentID] [int] NULL,
  [Actual] [int] NULL,
  [AssessDate] [datetime] NULL,
  CONSTRAINT [PK_CourseScheduleMark] PRIMARY KEY CLUSTERED ([CourseScheduleMarkID])
)
ON [PRIMARY]
GO