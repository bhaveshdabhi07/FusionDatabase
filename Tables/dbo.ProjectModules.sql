CREATE TABLE [dbo].[ProjectModules] (
  [ProjectModuleID] [int] IDENTITY NOT FOR REPLICATION,
  [ProjectModule] [varchar](50) NULL,
  [ProjectTypeID] [int] NULL,
  CONSTRAINT [PK_ProjectModules] PRIMARY KEY CLUSTERED ([ProjectModuleID])
)
ON [PRIMARY]
GO