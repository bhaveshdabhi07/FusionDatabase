CREATE TABLE [dbo].[SHIPPING_DETAIL] (
  [ShippingLineID] [bigint] IDENTITY,
  [ShippingDocID] [bigint] NULL,
  [LineDescription] [varchar](255) NULL,
  [LineGroup] [varchar](255) NULL,
  [MinValue] [money] NULL,
  [Units] [float] NULL,
  [Rate] [money] NULL,
  [Currency] [varchar](50) NULL,
  [VATRate] [float] NULL,
  [UsePercUnit] [bit] NULL,
  [UsePercRate] [bit] NULL,
  CONSTRAINT [PK_SHIPPING_DETAIL] PRIMARY KEY CLUSTERED ([ShippingLineID])
)
ON [PRIMARY]
GO