CREATE TABLE [dbo].[TimesheetLimitsStaff] (
  [TimesheetLimitStaffID] [int] IDENTITY,
  [TimesheetLimitID] [int] NOT NULL,
  [StaffID] [int] NOT NULL,
  CONSTRAINT [PK_TimesheetLimitsStaff] PRIMARY KEY CLUSTERED ([TimesheetLimitStaffID])
)
ON [PRIMARY]
GO