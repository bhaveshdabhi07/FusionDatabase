CREATE TABLE [dbo].[SHIPPING_DETAIL_RATE] (
  [DetailRateID] [bigint] IDENTITY NOT FOR REPLICATION,
  [ShippingLineID] [bigint] NULL,
  [CrossoverValue] [float] NULL,
  [Rate] [money] NULL
)
ON [PRIMARY]
GO