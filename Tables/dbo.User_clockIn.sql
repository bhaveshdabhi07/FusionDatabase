CREATE TABLE [dbo].[User_clockIn] (
  [ID] [int] IDENTITY,
  [UserID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [ClockIn] [datetime] NULL,
  [ClockOut] [datetime] NULL,
  [TimesheetTemplateID] [int] NULL,
  [DevApptID] [int] NULL,
  [FailedToClockOut] [bit] NULL,
  [ClockInType] [varchar](100) NULL,
  [BreakType] [int] NULL,
  [BackTime] [datetime] NULL,
  [Type] [varchar](500) NULL,
  [CallOutType] [int] NULL,
  [CallOutReason] [nvarchar](max) NULL,
  [SiteID] [int] NULL,
  [ClockInTypeID] [int] NULL,
  [Comment] [nvarchar](max) NULL,
  CONSTRAINT [PK_User_clockIn] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_User_clockIn_TimesheetTemplateID]
  ON [dbo].[User_clockIn] ([TimesheetTemplateID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_User_clockIn_UserID]
  ON [dbo].[User_clockIn] ([UserID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[User_clockIn]
  ADD CONSTRAINT [FK_User_clockIn_User_clockIn_DevApptID] FOREIGN KEY ([DevApptID]) REFERENCES [dbo].[DevAppointment] ([DevApptID])
GO

ALTER TABLE [dbo].[User_clockIn]
  ADD CONSTRAINT [FK_User_clockIn_User_clockIn_TimesheetTemplateID] FOREIGN KEY ([TimesheetTemplateID]) REFERENCES [dbo].[TimesheetTemplate] ([TimesheetTemplateID])
GO

ALTER TABLE [dbo].[User_clockIn]
  ADD CONSTRAINT [FK_User_clockIn_User_clockIn_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO