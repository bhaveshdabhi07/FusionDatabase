CREATE TABLE [dbo].[ReviewerArea] (
  [ReviewID] [int] NOT NULL,
  [ReviewerID] [int] NOT NULL,
  [ReviewAreaID] [int] NOT NULL,
  CONSTRAINT [PK_ReviewerArea_1] PRIMARY KEY CLUSTERED ([ReviewID], [ReviewerID], [ReviewAreaID])
)
ON [PRIMARY]
GO