CREATE TABLE [dbo].[OnboardSiteManager] (
  [SiteManagerID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [DepartmentID] [int] NULL,
  CONSTRAINT [PK_OnboardSiteManager] PRIMARY KEY CLUSTERED ([SiteManagerID])
)
ON [PRIMARY]
GO