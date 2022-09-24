CREATE TABLE [dbo].[JobTechnicianTimesheet] (
  [TechnicianTimesheetID] [bigint] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [DurationMinutes] [int] NULL,
  [Status] [varchar](100) NULL,
  [PauseDurationMinutes] [int] NULL,
  [PauseComments] [varchar](max) NULL,
  [JobTimeStatusID] [int] NULL,
  [OldJobTimeStatusID] [int] NULL,
  CONSTRAINT [PK_JobTechnicianTimesheet] PRIMARY KEY CLUSTERED ([TechnicianTimesheetID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO