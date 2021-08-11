CREATE TABLE [dbo].[MatrixSelectContact] (
  [MatrixSelectID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [Lookupid] [int] NULL,
  [Assigned] [int] NULL,
  [MatrixItemID] [int] NULL,
  CONSTRAINT [PK_MatrixSelectContact] PRIMARY KEY CLUSTERED ([MatrixSelectID])
)
ON [PRIMARY]
GO