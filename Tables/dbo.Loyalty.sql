CREATE TABLE [dbo].[Loyalty] (
  [LoyaltyID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [ContactID] [int] NULL,
  [DocID] [bigint] NULL,
  [DocDate] [datetime] NULL,
  [Amount] [decimal](18, 2) NULL,
  [Points] [int] NULL,
  [Voucher] [uniqueidentifier] NULL,
	[Redeemed] [bit] NULL,
  CONSTRAINT [PK_Loyalty] PRIMARY KEY CLUSTERED ([LoyaltyID])
)
ON [PRIMARY]
GO