CREATE TABLE [dbo].[MatrixSelect] (
  [MatrixSelectID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [Lookupid] [int] NULL,
  [Assigned] [int] NULL,
  [MatrixItemID] [int] NULL,
  CONSTRAINT [PK_MatrixSelect] PRIMARY KEY CLUSTERED ([MatrixSelectID])
)
ON [PRIMARY]
GO