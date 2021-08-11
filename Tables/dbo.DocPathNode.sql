CREATE TABLE [dbo].[DocPathNode] (
  [DocPathNodeID] [int] IDENTITY NOT FOR REPLICATION,
  [NodePath] [varchar](255) NULL,
  [entityid] [int] NULL,
  [entitycontact] [int] NULL,
  [CourseID] [int] NULL,
  CONSTRAINT [PK_DocPathNode] PRIMARY KEY CLUSTERED ([DocPathNodeID])
)
ON [PRIMARY]
GO