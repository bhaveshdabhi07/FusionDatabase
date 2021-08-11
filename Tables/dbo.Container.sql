CREATE TABLE [dbo].[Container] (
  [ContainerID] [int] IDENTITY,
  [Warehouse] [varchar](50) NULL,
  [Container] [varchar](50) NULL,
  [Division] [varchar](50) NULL,
  [Code] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([ContainerID])
)
ON [PRIMARY]
GO