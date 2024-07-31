CREATE TABLE [dbo].[BinAdditional] (
  [BinAdditionalId] [bigint] IDENTITY,
  [LookupId] [int] NULL,
  [LinkLookupID] [int] NULL,
  [BinRow] [bigint] NULL,
  [BinNumber] [bigint] NULL,
  [BinLevel] [bigint] NULL,
  [BinRank] [int] NULL,
  [Width] [decimal](10, 2) NULL,
  [Length] [decimal](10, 2) NULL,
  [Height] [decimal](10, 2) NULL,
  [MaxPallets] [int] NULL,
  [IsPickface] [bit] NULL,
  [IsReceivingBay] [bit] NULL,
  [IsDispatchBay] [bit] NULL,
  PRIMARY KEY CLUSTERED ([BinAdditionalId])
)
ON [PRIMARY]
GO