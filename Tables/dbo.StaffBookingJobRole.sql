CREATE TABLE [dbo].[StaffBookingJobRole] (
  [StaffBookingJobRoleID] [int] IDENTITY,
  [StaffCalendarID] [int] NOT NULL,
  [JobRoleID] [int] NOT NULL,
  CONSTRAINT [PK_StaffBookingJobRole] PRIMARY KEY CLUSTERED ([StaffBookingJobRoleID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffBookingJobRole]
  ADD CONSTRAINT [FK_StaffBookingJobRole_Lookup] FOREIGN KEY ([JobRoleID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[StaffBookingJobRole]
  ADD CONSTRAINT [FK_StaffBookingJobRole_StaffCalendar] FOREIGN KEY ([StaffCalendarID]) REFERENCES [dbo].[StaffCalendar] ([StaffCalendarID])
GO