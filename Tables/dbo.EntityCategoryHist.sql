CREATE TABLE [dbo].[EntityCategoryHist] (
  [EntityCatHistID] [int] IDENTITY,
  [FromEntityCategoryID] [int] NULL,
  [ToEntityCategoryID] [int] NULL,
  [EntityID] [int] NULL,
  [ChangeDate] [datetime] NULL,
  [ChangedBy] [int] NULL,
  CONSTRAINT [PK_EntityCategoryHist] PRIMARY KEY CLUSTERED ([EntityCatHistID])
)
ON [PRIMARY]
GO