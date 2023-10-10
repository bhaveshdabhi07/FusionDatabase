CREATE TABLE [dbo].[ClaimRestrictionConfig] (
  [ClaimRestrictionID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [MaxValue] [money] NULL,
  [UserList] [varchar](2000) NULL,
  CONSTRAINT [PK_ClaimRestrictionConfig] PRIMARY KEY CLUSTERED ([ClaimRestrictionID])
)
ON [PRIMARY]
GO