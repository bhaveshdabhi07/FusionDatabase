CREATE TABLE [dbo].[_TempLineItem] (
  [TempLineID] [int] IDENTITY,
  [StockCode] [nvarchar](500) NULL,
  [qty] [int] NULL,
  [IsRental] [bit] NULL,
  [Duration] [int] NULL,
  [ReportCat] [nvarchar](500) NULL,
  [Container] [nvarchar](500) NULL
)
ON [PRIMARY]
GO