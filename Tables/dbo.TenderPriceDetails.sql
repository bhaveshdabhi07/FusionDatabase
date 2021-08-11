CREATE TABLE [dbo].[TenderPriceDetails] (
  [TenderPriceID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [TenderQty] [float] NULL,
  [TenderPrice] [float] NULL,
  [OPTenderID] [int] NULL,
  CONSTRAINT [PK_TenderPriceDetails] PRIMARY KEY CLUSTERED ([TenderPriceID])
)
ON [PRIMARY]
GO