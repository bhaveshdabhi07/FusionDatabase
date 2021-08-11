CREATE TABLE [dbo].[ProjectContainers] (
  [ProjectContainerID] [int] IDENTITY,
  [ProjectID] [int] NOT NULL,
  [ContainerID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ProjectContainerID])
)
ON [PRIMARY]
GO