CREATE TABLE [dbo].[ProjectManagers] (
  [ProjectManagerID] [int] IDENTITY,
  [ProjectID] [int] NULL,
  [StaffID] [int] NULL,
  CONSTRAINT [PK_ProjectManagers_1] PRIMARY KEY CLUSTERED ([ProjectManagerID])
)
ON [PRIMARY]
GO