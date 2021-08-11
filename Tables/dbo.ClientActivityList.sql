CREATE TABLE [dbo].[ClientActivityList] (
  [ClientActivityListID] [int] IDENTITY NOT FOR REPLICATION,
  [ClientActivityID] [int] NULL,
  [DateIssued] [datetime] NULL,
  [StartDate] [datetime] NULL,
  [DateDue] [datetime] NULL,
  [DateFollowUp] [datetime] NULL,
  [PriorityID] [int] NULL,
  [StatusID] [int] NULL,
  [Completed] [bit] NULL,
  [ActivityType] [int] NULL,
  [OwnerID] [int] NULL,
  [IssuedByID] [int] NULL,
  [LinkedActivityID] [int] NULL,
  [ListNotes] [varchar](8000) NULL,
  [ProjectID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [PercCompleted] [tinyint] NULL,
  [LinkedTasks] [varchar](1000) NULL,
  [ActivityTypeID] [int] NULL,
  [ModuleID] [int] NULL,
  [Escalation] [int] NULL,
  [EscalationInterval1] [datetime] NULL,
  [EscalationInterval2] [datetime] NULL,
  [EscalationInterval3] [datetime] NULL,
  [EscalationInterval4] [datetime] NULL,
  [EscalationInterval5] [datetime] NULL,
  [cr] [int] NULL,
  [sent] [bit] NULL,
  [DailySent] [bit] NULL,
  [EstHours] [float] NULL,
  [CreatedBy] [int] NULL,
  [IsApproved] [bit] NULL,
  [GeneralDescription] [varchar](255) NULL,
  [Approved] [bit] NULL,
  [outofspec] [bit] NULL,
  [NeedInvoice] [bit] NULL,
  [isCompleted] [bit] NULL,
  [HasAction] [bit] NULL,
  [IsApprovedBy] [int] NULL,
  [ApprovedByDateTime] [datetime] NULL,
  [severityID] [int] NULL,
  [TempID] [varchar](5000) NULL,
  [CopiedFromClientActivityListID] [int] NULL,
  CONSTRAINT [PK_ClientActivityList] PRIMARY KEY CLUSTERED ([ClientActivityListID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_IssuedByID]
  ON [dbo].[ClientActivityList] ([IssuedByID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_ModuleID]
  ON [dbo].[ClientActivityList] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_OwnerID]
  ON [dbo].[ClientActivityList] ([OwnerID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_PriorityID]
  ON [dbo].[ClientActivityList] ([PriorityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_ProjectID]
  ON [dbo].[ClientActivityList] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_SeverityID]
  ON [dbo].[ClientActivityList] ([severityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityList_StatusID]
  ON [dbo].[ClientActivityList] ([StatusID])
  ON [PRIMARY]
GO