CREATE TABLE [dbo].[EntityDocumentLink] (
  [ID] [int] IDENTITY,
  [EntityDocumentID] [int] NOT NULL,
  [LinkEntityDocumentID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentGroup_EntityDocument] FOREIGN KEY ([EntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO

ALTER TABLE [dbo].[EntityDocumentLink]
  ADD CONSTRAINT [FK_EntityDocumentGroup_EntityDocument2] FOREIGN KEY ([LinkEntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO