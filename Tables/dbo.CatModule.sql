CREATE TABLE [dbo].[CatModule] (
  [CatModuleID] [int] IDENTITY,
  [BussGroupId] [int] NULL,
  [Description] [varchar](255) NOT NULL,
  [CatGroupID] [int] NULL,
  PRIMARY KEY CLUSTERED ([CatModuleID])
)
ON [PRIMARY]
GO