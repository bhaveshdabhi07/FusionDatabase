CREATE TABLE [dbo].[EntitySector] (
  [EntitySectorID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Sector] [int] NULL,
  [SectorID] [int] NULL,
  CONSTRAINT [PK__EntitySe__254D5F3006A47E73] PRIMARY KEY CLUSTERED ([EntitySectorID])
)
ON [PRIMARY]
GO