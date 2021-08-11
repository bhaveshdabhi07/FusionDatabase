CREATE TABLE [dbo].[UserContainers] (
  [UserContainerID] [int] IDENTITY,
  [UserID] [int] NULL,
  [ContainerID] [int] NULL,
  CONSTRAINT [PK_UserContainers] PRIMARY KEY CLUSTERED ([UserContainerID])
)
ON [PRIMARY]
GO