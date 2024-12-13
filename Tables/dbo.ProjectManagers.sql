CREATE TABLE [dbo].[ProjectManagers] (
  [ProjectManagerID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  [isProjectManager] [bit] NULL,
  [isStakeHolder1] [bit] NULL,
  [isStakeHolder2] [bit] NULL,
  [isStakeHolder3] [bit] NULL,
  [isStakeHolder4] [bit] NULL,
  [isStakeHolder5] [bit] NULL,
  CONSTRAINT [PK_ProjectManagers_1] PRIMARY KEY CLUSTERED ([ProjectManagerID])
)
ON [PRIMARY]
GO