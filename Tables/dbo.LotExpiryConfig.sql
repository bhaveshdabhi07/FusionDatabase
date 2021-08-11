CREATE TABLE [dbo].[LotExpiryConfig] (
  [LotExpiryID] [int] IDENTITY,
  [ExpiryNo] [int] NULL,
  [Color] [varchar](10) NULL,
  CONSTRAINT [PK_LotExpiryConfig] PRIMARY KEY CLUSTERED ([LotExpiryID])
)
ON [PRIMARY]
GO