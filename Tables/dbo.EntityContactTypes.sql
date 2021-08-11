CREATE TABLE [dbo].[EntityContactTypes] (
  [EntityContactTypeID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [ContactTypeID] [int] NULL,
  CONSTRAINT [PK_EntityContactTypes] PRIMARY KEY CLUSTERED ([EntityContactTypeID])
)
ON [PRIMARY]
GO