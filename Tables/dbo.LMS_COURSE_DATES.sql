CREATE TABLE [dbo].[LMS_COURSE_DATES] (
  [CourseDateID] [int] IDENTITY,
  [CourseID] [int] NULL,
  [StartDate] [date] NULL,
  [StartTime] [time] NULL,
  [DurationHours] [int] NULL,
  [DurationMinutes] [int] NULL,
  CONSTRAINT [PK_LMS_COURSE_DATES] PRIMARY KEY CLUSTERED ([CourseDateID])
)
ON [PRIMARY]
GO