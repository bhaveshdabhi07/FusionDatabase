CREATE TABLE [dbo].[EntityDivision] (
  [EntityDivisionID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_EntityDivision] PRIMARY KEY CLUSTERED ([EntityDivisionID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_EntityDivision_DivisionID]
  ON [dbo].[EntityDivision] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_EntityDivision_EntityID]
  ON [dbo].[EntityDivision] ([EntityID])
  ON [PRIMARY]
GO