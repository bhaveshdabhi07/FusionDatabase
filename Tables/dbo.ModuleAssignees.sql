CREATE TABLE [dbo].[ModuleAssignees] (
  [ModAssID] [int] IDENTITY NOT FOR REPLICATION,
  [ModuleID] [int] NULL,
  [StaffID] [int] NULL,
  [TeamID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  CONSTRAINT [PK_ModuleAssignees] PRIMARY KEY CLUSTERED ([ModAssID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_ModuleAssignees_ModuleID]
  ON [dbo].[ModuleAssignees] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ModuleAssignees_StaffID]
  ON [dbo].[ModuleAssignees] ([StaffID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_ModuleAssignees_TeamID]
  ON [dbo].[ModuleAssignees] ([TeamID])
  ON [PRIMARY]
GO