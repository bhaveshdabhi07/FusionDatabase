CREATE TABLE [dbo].[SHIPPING_DETAIL_LINK] (
  [ShippingDetailLinkID] [bigint] IDENTITY NOT FOR REPLICATION,
  [ShippingDocID] [bigint] NULL,
  [LineDescription] [varchar](255) NULL,
  [LinkedTo] [varchar](255) NULL,
  [SumOf] [varchar](10) NULL
)
ON [PRIMARY]
GO