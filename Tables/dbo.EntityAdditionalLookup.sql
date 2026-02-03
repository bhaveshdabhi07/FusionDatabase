CREATE TABLE [dbo].[EntityAdditionalLookup] (
  [EntityAdditionalLookupID] [int] IDENTITY,
  [EntityID] [int] NOT NULL,
  [LookupID] [int] NOT NULL,
  CONSTRAINT [PK_EntityAdditionalLookup] PRIMARY KEY CLUSTERED ([EntityAdditionalLookupID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityAdditionalLookup]
  ADD CONSTRAINT [FK_EntityAdditionalLookup_EntityID] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[EntityAdditionalLookup]
  ADD CONSTRAINT [FK_EntityAdditionalLookup_LookupID] FOREIGN KEY ([LookupID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO