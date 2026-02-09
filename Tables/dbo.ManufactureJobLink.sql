CREATE TABLE [dbo].[ManufactureJobLink] (
  [ID] [int] IDENTITY,
  [AccMANUFACTUREID] [bigint] NOT NULL,
  [ProjectID] [int] NOT NULL,
  CONSTRAINT [PK_ManufactureJobLink] PRIMARY KEY CLUSTERED ([ID]),
  CONSTRAINT [UQ_ManufactureJobLink_AccMANUFACTURE_Project] UNIQUE ([AccMANUFACTUREID], [ProjectID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_ManufactureJobLink_AccMANUFACTUREID]
  ON [dbo].[ManufactureJobLink] ([AccMANUFACTUREID])
  INCLUDE ([ProjectID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[ManufactureJobLink]
  ADD CONSTRAINT [FK_ManufactureJobLink_AccMANUFACTURE] FOREIGN KEY ([AccMANUFACTUREID]) REFERENCES [dbo].[AccMANUFACTURE] ([DocID])
GO

ALTER TABLE [dbo].[ManufactureJobLink]
  ADD CONSTRAINT [FK_ManufactureJobLink_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO