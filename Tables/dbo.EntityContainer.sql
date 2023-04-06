CREATE TABLE [dbo].[EntityContainer] (
  [EntityContainerID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [ContainerID] [int] NULL,
  PRIMARY KEY CLUSTERED ([EntityContainerID])
)
ON [PRIMARY]
GO