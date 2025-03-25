CREATE TABLE [dbo].[EntityDocumentComments] (
  [Id] [int] IDENTITY,
  [EntityDocumentID] [int] NOT NULL,
  [Comments] [varchar](200) NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_EntityDocumentComments] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityDocumentComments]
  ADD CONSTRAINT [FK_EntityDocumentComments_EntityDocument] FOREIGN KEY ([EntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO