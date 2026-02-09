CREATE TABLE [dbo].[ManufactureJobLink] (
  [ID] [int] IDENTITY,
  [AccMANUFACTUREID] [bigint] NOT NULL,
  [ProjectID] [int] NOT NULL,
  CONSTRAINT [PK_ManufactureJobLink] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[ManufactureJobLink]
  ADD CONSTRAINT [FK_ManufactureJobLink_AccMANUFACTURE] FOREIGN KEY ([AccMANUFACTUREID]) REFERENCES [dbo].[AccMANUFACTURE] ([DocID])
GO

ALTER TABLE [dbo].[ManufactureJobLink]
  ADD CONSTRAINT [FK_ManufactureJobLink_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO