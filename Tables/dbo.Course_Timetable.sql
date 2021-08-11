CREATE TABLE [dbo].[Course_Timetable] (
  [TimetableID] [int] IDENTITY,
  [CourseID] [int] NULL,
  [PeriodDate] [datetime] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [QualificationID] [int] NULL,
  [AssignmentID] [int] NULL,
  [ExamID] [int] NULL,
  [Topic] [varchar](255) NULL,
  [Colour] [varchar](255) NULL,
  [InstructorID] [int] NULL,
  [UnitStandardID] [int] NULL,
  CONSTRAINT [PK_Course_Timetable] PRIMARY KEY CLUSTERED ([TimetableID])
)
ON [PRIMARY]
GO