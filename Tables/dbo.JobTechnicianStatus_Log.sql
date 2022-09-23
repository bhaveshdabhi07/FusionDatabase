CREATE TABLE [dbo].[JobTechnicianStatus_Log] (
  [JobTechStatusLogID] [bigint] IDENTITY,
  [JobTechnicianTimesheetID] [int] NULL,
  [ChangedFromStatusID] [int] NULL,
  [ChangedToStatusID] [int] NULL,
  [ChangedDate] [datetime] NULL,
  [UserID] [int] NULL,
  [Geolocation] [varchar](max) NULL,
  [Comments] [varchar](max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO