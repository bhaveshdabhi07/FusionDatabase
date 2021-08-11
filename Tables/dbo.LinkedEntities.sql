CREATE TABLE [dbo].[LinkedEntities] (
  [LinkedEntityID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [ProjectID] [int] NULL,
  CONSTRAINT [PK_LinkedEntities] PRIMARY KEY CLUSTERED ([LinkedEntityID])
)
ON [PRIMARY]
GO