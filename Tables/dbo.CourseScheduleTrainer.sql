CREATE TABLE [dbo].[CourseScheduleTrainer] (
  [CourseScheduleTrainerID] [int] IDENTITY,
  [CourseScheduleID] [int] NULL,
  [entitycontactID] [int] NULL,
  [CourseScheduleDaysID] [int] NULL,
  CONSTRAINT [PK_CourseScheduleTrainer] PRIMARY KEY CLUSTERED ([CourseScheduleTrainerID])
)
ON [PRIMARY]
GO