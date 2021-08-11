CREATE TABLE [dbo].[AttendanceRegister] (
  [AttendanceRegisterID] [int] IDENTITY,
  [CourseScheduleID] [int] NULL,
  [LearnerID] [int] NULL,
  [TrainingDate] [datetime] NULL,
  [Present] [bit] NULL,
  [certificateprinted] [char](10) NULL,
  [Date] [datetime] NULL,
  CONSTRAINT [PK_AttendanceRegister] PRIMARY KEY CLUSTERED ([AttendanceRegisterID])
)
ON [PRIMARY]
GO