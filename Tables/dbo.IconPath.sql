CREATE TABLE [dbo].[IconPath] (
  [ID] [int] IDENTITY NOT FOR REPLICATION,
  [TaskID] [int] NULL,
  [IconPath] [varchar](100) NULL,
  [IconMuskPath] [varchar](100) NULL
)
ON [PRIMARY]
GO