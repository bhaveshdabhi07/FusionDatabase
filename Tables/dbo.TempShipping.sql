CREATE TABLE [dbo].[TempShipping] (
  [ShippingDocID] [bigint] NULL,
  [ShippingLineID] [bigint] NULL,
  [LineGroup] [varchar](255) NULL,
  [LineDescription] [varchar](255) NULL,
  [MinValue] [money] NULL,
  [Units] [float] NULL,
  [UnitMultiplier] [float] NULL,
  [Currency] [varchar](50) NULL,
  [Rate] [money] NULL,
  [RateMultiplier] [float] NULL,
  [ROE] [money] NULL,
  [VATRate] [float] NULL,
  [Total] [money] NULL
)
ON [PRIMARY]
GO