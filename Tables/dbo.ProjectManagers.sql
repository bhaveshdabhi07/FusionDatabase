CREATE TABLE [dbo].[ProjectManagers] (
  [ProjectManagerID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  [isProjectManager] [bit] NULL,
  [isRegionalPlanner] [bit] NULL,
  [isPlanner] [bit] NULL,
  [isRegionalManager] [bit] NULL,
  CONSTRAINT [PK_ProjectManagers_1] PRIMARY KEY CLUSTERED ([ProjectManagerID])
)
ON [PRIMARY]
GO