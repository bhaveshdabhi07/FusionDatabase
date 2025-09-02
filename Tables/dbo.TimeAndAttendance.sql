CREATE TABLE [dbo].[TimeAndAttendance] (
  [ID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [GeoLocation] [geography] NULL,
  [ClockIn] [datetime] NULL,
  [ClockOut] [datetime] NULL,
  [JobTitleID] [int] NULL,
  [ShiftTypeID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  [PauseReasonID] [int] NULL,
  [ClockTypeID] [int] NULL,
  [ApprovalStatusID] [int] NULL,
  [Comments] [varchar](1000) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([ApprovalStatusID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([ClockTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([PauseReasonID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[TimeAndAttendance]
  ADD FOREIGN KEY ([StaffCalendarID]) REFERENCES [dbo].[StaffCalendar] ([StaffCalendarID])
GO