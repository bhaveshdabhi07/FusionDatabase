CREATE TABLE [dbo].[MatrixGroup] (
  [MatrixGroupID] [int] IDENTITY NOT FOR REPLICATION,
  [Group] [varchar](50) NULL,
  [Rank] [tinyint] NULL,
  CONSTRAINT [PK_MatrixGroup] PRIMARY KEY CLUSTERED ([MatrixGroupID])
)
ON [PRIMARY]
GO