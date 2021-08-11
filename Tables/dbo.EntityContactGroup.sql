CREATE TABLE [dbo].[EntityContactGroup] (
  [EntityContactGroupID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [GroupID] [int] NULL,
  CONSTRAINT [PK_EntityContactGroup] PRIMARY KEY CLUSTERED ([EntityContactGroupID])
)
ON [PRIMARY]
GO