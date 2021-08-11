CREATE TABLE [dbo].[EntityGroup] (
  [EntityGroupID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [GroupID] [int] NULL,
  CONSTRAINT [PK_EntityGroup] PRIMARY KEY CLUSTERED ([EntityGroupID])
)
ON [PRIMARY]
GO