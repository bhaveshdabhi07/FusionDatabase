CREATE TABLE [dbo].[DevAppointment] (
  [DevApptID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Date] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [IsAllDayAppt] [tinyint] NULL,
  [Subject] [nvarchar](2000) NULL,
  [Notes] [varchar](8000) NULL,
  [RemindBeforeMins] [int] NULL,
  [CreateUserId] [int] NULL,
  [ForUserId] [int] NULL,
  [Dismissed] [tinyint] NULL,
  [IsConfirmed] [tinyint] NULL,
  [IsNewClient] [tinyint] NULL,
  [DoReminder] [tinyint] NULL,
  [CalColour] [bigint] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [OutOfSpec] [tinyint] NULL,
  [NeedInvoice] [int] NULL,
  [ActivityTypeID] [int] NULL,
  [GroupID] [int] NULL,
  [JobTaskID] [int] NULL,
  [JobID] [int] NULL,
  [JobName] [varchar](50) NULL,
  [JobTask] [varchar](50) NULL,
  [JobTaskName] [varchar](50) NULL,
  [StaffCurrentRate] [float] NULL,
  [approved] [bit] NULL,
  [TASKTYPEID] [int] NULL,
  [InvoiceNo] [varchar](20) NULL,
  [Completed] [bit] NULL,
  [ClientActivityListItemID] [int] NULL,
  [GeneralDescription] [varchar](1000) NULL,
  [DevApptStatus] [int] NULL,
  [UniqueGroupID] [bigint] NULL,
  [DateAuthorised] [datetime] NULL,
  [DatePosted] [datetime] NULL,
  [ClientActivityListID] [int] NULL,
  CONSTRAINT [PK_DevAppointment] PRIMARY KEY CLUSTERED ([DevApptID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_DevApptStatus]
  ON [dbo].[DevAppointment] ([DevApptStatus])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_EntityContactID]
  ON [dbo].[DevAppointment] ([EntityContactID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_EntityID]
  ON [dbo].[DevAppointment] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_ForUserID]
  ON [dbo].[DevAppointment] ([ForUserId])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_ModuleID]
  ON [dbo].[DevAppointment] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DevAppointment_ProjectID]
  ON [dbo].[DevAppointment] ([ProjectID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[DevAppointment]
  ADD CONSTRAINT [FK_DevAppointment_ClientActivityList] FOREIGN KEY ([ClientActivityListID]) REFERENCES [dbo].[ClientActivityList] ([ClientActivityListID])
GO

ALTER TABLE [dbo].[DevAppointment]
  ADD CONSTRAINT [FK_DevAppointment_ForUserID] FOREIGN KEY ([ForUserId]) REFERENCES [dbo].[Users] ([UserID])
GO