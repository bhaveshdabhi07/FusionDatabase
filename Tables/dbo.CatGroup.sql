CREATE TABLE [dbo].[CatGroup] (
  [CatGroupID] [int] IDENTITY,
  [BussGroupID] [int] NULL,
  [Description] [varchar](255) NULL,
  PRIMARY KEY CLUSTERED ([CatGroupID])
)
ON [PRIMARY]
GO