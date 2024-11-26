CREATE TABLE [dbo].[EntityDocumentConfig] (
  [ID] [int] IDENTITY,
  [DocumentTypeID] [int] NOT NULL,
  [IsExpireable] [bit] NOT NULL DEFAULT (0),
  [IsVersionable] [bit] NOT NULL DEFAULT (0),
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityDocumentConfig]
  ADD CONSTRAINT [FK_EntityDocumentConfig_Lookup] FOREIGN KEY ([DocumentTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO