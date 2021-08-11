CREATE TABLE [dbo].[TimesheetLimitsEmails] (
  [TimesheetLimitsEmailID] [int] IDENTITY,
  [TimesheetLimitID] [int] NOT NULL,
  [ModuleID] [int] NOT NULL,
  CONSTRAINT [PK_TimesheetLimitsEmails] PRIMARY KEY CLUSTERED ([TimesheetLimitsEmailID])
)
ON [PRIMARY]
GO