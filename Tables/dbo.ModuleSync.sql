CREATE TABLE [dbo].[ModuleSync] (
  [ModuleSyncId] [int] IDENTITY NOT FOR REPLICATION,
  [ModuleID] [int] NULL,
  [StaffID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EntryID] [varchar](150) NULL,
  [LastSyncDate] [datetime] NULL,
  CONSTRAINT [PK_ModuleSync] PRIMARY KEY CLUSTERED ([ModuleSyncId])
)
ON [PRIMARY]
GO