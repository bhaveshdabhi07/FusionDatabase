CREATE TABLE [dbo].[EntityDocumentLearner] (
  [EntityDocumentID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  CONSTRAINT [PK_EntityDocumentLearner] PRIMARY KEY CLUSTERED ([EntityDocumentID])
)
ON [PRIMARY]
GO