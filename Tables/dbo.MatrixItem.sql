CREATE TABLE [dbo].[MatrixItem] (
  [MatrixItemID] [int] IDENTITY NOT FOR REPLICATION,
  [MatrixGroupID] [int] NULL,
  [Item] [varchar](50) NULL,
  [Rank] [tinyint] NULL,
  [Rate] [int] NULL,
  CONSTRAINT [PK_MatrixItems] PRIMARY KEY CLUSTERED ([MatrixItemID])
)
ON [PRIMARY]
GO