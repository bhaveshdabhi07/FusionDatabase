CREATE TABLE [dbo].[LinkedActivities] (
  [LinkedActivityID] [int] IDENTITY,
  [FromDocID] [bigint] NULL,
  [FromDocType] [varchar](1000) NULL,
  [ToDocID] [bigint] NULL,
  [ToDocType] [varchar](1000) NULL,
  CONSTRAINT [PK_LinkedActivities] PRIMARY KEY CLUSTERED ([LinkedActivityID])
)
ON [PRIMARY]
GO