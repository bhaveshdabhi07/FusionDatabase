CREATE TABLE [dbo].[JobTechnicianTimesheet] (
  [TechnicianTimesheetID] [bigint] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [DurationMinutes] [int] NULL
)
ON [PRIMARY]
GO