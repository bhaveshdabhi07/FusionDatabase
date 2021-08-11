CREATE TABLE [dbo].[MonthlyTimesheetHistory] (
  [EmailID] [int] IDENTITY,
  [UserID] [int] NULL,
  [Month] [int] NULL,
  PRIMARY KEY CLUSTERED ([EmailID])
)
ON [PRIMARY]
GO