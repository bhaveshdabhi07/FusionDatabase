CREATE TABLE [dbo].[ModuleHours] (
  [ModuleHoursID] [int] IDENTITY NOT FOR REPLICATION,
  [ModuleID] [int] NULL,
  [DevApptID] [int] NULL,
  [TimesheetID] [int] NULL,
  [Hours] [float] NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_ModuleHours] PRIMARY KEY CLUSTERED ([ModuleHoursID])
)
ON [PRIMARY]
GO