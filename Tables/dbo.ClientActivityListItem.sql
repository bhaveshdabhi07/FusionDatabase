CREATE TABLE [dbo].[ClientActivityListItem] (
  [ClientActivityListItemID] [int] IDENTITY,
  [ClientActivityListID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [FName] [varchar](1000) NULL,
  [ChangeTypeID] [int] NULL,
  [Description] [varchar](8000) NULL,
  [Reason] [varchar](8000) NULL,
  [ModifiedUserID] [int] NULL,
  [CreatedBy] [int] NULL,
  [EstimatedHours] [float] NULL,
  [AssignedTo] [int] NULL,
  [ModuleID] [int] NULL,
  [IsComplete] [bit] NULL,
  [IsCancelled] [bit] NULL,
  [ScreenshotPath] [varchar](250) NULL,
  [IsMilestone] [bit] NULL,
  [IsNotQuotedFor] [bit] NULL,
  [IsBillable] [bit] NULL,
  [IsApproved] [bit] NULL,
  [IsAuthorised] [bit] NULL,
  [IsAuthorisedBy] [varchar](50) NULL,
  [IsAuthorisedDate] [datetime] NULL,
  [DueDate] [datetime] NULL,
  [StatusID] [int] NULL,
  [TempID] [varchar](5000) NULL,
  [CompletedDate] [datetime] NULL,
  [Comment] [varchar](8000) NULL,
  CONSTRAINT [PK_ClientActivityListItem] PRIMARY KEY CLUSTERED ([ClientActivityListItemID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_AssignedTo]
  ON [dbo].[ClientActivityListItem] ([AssignedTo])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_ChangeTypeID]
  ON [dbo].[ClientActivityListItem] ([ChangeTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_ClientActivityListID]
  ON [dbo].[ClientActivityListItem] ([ClientActivityListID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_CreatedBy]
  ON [dbo].[ClientActivityListItem] ([CreatedBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_IsAuthorisedBy]
  ON [dbo].[ClientActivityListItem] ([IsAuthorisedBy])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_ModifiedUserID]
  ON [dbo].[ClientActivityListItem] ([ModifiedUserID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_ModuleID]
  ON [dbo].[ClientActivityListItem] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ClientActivityListItem_StatusID]
  ON [dbo].[ClientActivityListItem] ([StatusID])
  ON [PRIMARY]
GO