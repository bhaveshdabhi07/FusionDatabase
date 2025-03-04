CREATE TABLE [dbo].[Timesheet] (
  [TimesheetID] [int] IDENTITY NOT FOR REPLICATION,
  [TimesheetDate] [datetime] NULL,
  [DeveloperID] [int] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [ProjectStatus] [varchar](8000) NULL,
  [HoursDone] [decimal](18, 2) NULL,
  [ProjectTypeID] [int] NULL,
  [EntityContactID] [int] NULL,
  [EntityID] [int] NULL,
  [DevApptID] [int] NULL,
  [OutOfSpec] [tinyint] NULL,
  [NeedInvoice] [int] NULL,
  [InvoiceID] [int] NULL,
  [JobTaskID] [char](10) NULL,
  [JobTaskname] [varchar](50) NULL,
  [Jobname] [varchar](50) NULL,
  [DevCurrentRate] [float] NULL,
  [Approved] [bit] NULL,
  [Billed] [int] NULL,
  [InvoiceNo] [varchar](20) NULL,
  [CapturedDate] [datetime] NULL,
  [Declined] [bit] NULL,
  [UniqueGroupID] [bigint] NULL,
  [Location] [nvarchar](4000) NULL,
  [Signature] [image] NULL,
  [DateAuthorised] [datetime] NULL,
  [DatePosted] [datetime] NULL,
  [StockManufTypeID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [OutookItemID] [varchar](255) NULL,
  [GroupID] [uniqueidentifier] NULL,
  CONSTRAINT [PK_Timesheet] PRIMARY KEY CLUSTERED ([TimesheetID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_Date]
  ON [dbo].[Timesheet] ([TimesheetDate])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_DevApptID]
  ON [dbo].[Timesheet] ([DevApptID] DESC)
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_DeveloperID]
  ON [dbo].[Timesheet] ([DeveloperID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_EntityContactID]
  ON [dbo].[Timesheet] ([EntityContactID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_EntityID]
  ON [dbo].[Timesheet] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_ModuleID]
  ON [dbo].[Timesheet] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Timesheet_ProjectID]
  ON [dbo].[Timesheet] ([ProjectID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[Timesheet]
  ADD CONSTRAINT [FK_Timesheet_DeveloperID] FOREIGN KEY ([DeveloperID]) REFERENCES [dbo].[Users] ([UserID])
GO