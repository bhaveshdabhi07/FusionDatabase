CREATE TABLE [dbo].[TimesheetBilling] (
  [TimesheetBillingID] [bigint] IDENTITY,
  [TimesheetID] [int] NULL,
  [DivisionID] [int] NULL,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  [ModuleID] [int] NULL,
  [TimesheetDate] [datetime] NULL,
  [TotalHours] [decimal](18, 4) NULL,
  [Subject] [nvarchar](2000) NULL,
  [Notes] [varchar](8000) NULL,
  [ClientRef] [varchar](1000) NULL,
  [UserID] [int] NULL,
  [BillingStatusID] [int] NULL,
  [LineStatusID] [int] NULL,
  [OverrideRate] [money] NULL,
  [LineID] [int] NULL,
  [IsComplete] [bit] NULL,
  [DateCompleted] [datetime] NULL,
  [DocType] [varchar](100) NULL,
  [OnWIP] [bit] NULL,
  [PayrollStatusID] [int] NULL,
  [IsPayrollComplete] [bit] NULL,
  [SLAHoursApplied] [float] NULL,
  [PayrollLineID] [int] NULL,
  CONSTRAINT [PK_TimesheetBilling] PRIMARY KEY CLUSTERED ([TimesheetBillingID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_BillingStatusID]
  ON [dbo].[TimesheetBilling] ([BillingStatusID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_DivisionID]
  ON [dbo].[TimesheetBilling] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_EntityID]
  ON [dbo].[TimesheetBilling] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_IsComplete]
  ON [dbo].[TimesheetBilling] ([IsComplete])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_LineID]
  ON [dbo].[TimesheetBilling] ([LineID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_LineStatusID]
  ON [dbo].[TimesheetBilling] ([LineStatusID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_ModuleID]
  ON [dbo].[TimesheetBilling] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_ProjectID]
  ON [dbo].[TimesheetBilling] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_TimesheetDate]
  ON [dbo].[TimesheetBilling] ([TimesheetDate])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_TimesheetID]
  ON [dbo].[TimesheetBilling] ([TimesheetID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_TimesheetBilling_UserID]
  ON [dbo].[TimesheetBilling] ([UserID])
  ON [PRIMARY]
GO