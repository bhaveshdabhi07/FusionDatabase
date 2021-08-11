CREATE TABLE [dbo].[intEngineTimerSchedule] (
  [ScheduleID] [int] IDENTITY,
  [Action] [varchar](100) NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [Active] [bit] NULL CONSTRAINT [DF_intEngineTimerSchedule_Active] DEFAULT (1),
  [Continous] [bit] NULL CONSTRAINT [DF_intEngineTimerSchedule_Continous] DEFAULT (0),
  [LastRunTime] [datetime] NULL
)
ON [PRIMARY]
GO