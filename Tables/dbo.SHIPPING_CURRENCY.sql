CREATE TABLE [dbo].[SHIPPING_CURRENCY] (
  [ShippingCurrencyID] [bigint] IDENTITY NOT FOR REPLICATION,
  [ShippingDocID] [bigint] NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL
)
ON [PRIMARY]
GO