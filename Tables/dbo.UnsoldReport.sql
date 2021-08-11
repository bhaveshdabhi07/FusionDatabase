CREATE TABLE [dbo].[UnsoldReport] (
  [UnsoldReportID] [int] IDENTITY,
  [IMNumber] [nvarchar](50) NULL,
  [Description] [nvarchar](max) NULL,
  [Destination] [int] NULL,
  [Brand] [int] NULL,
  [PackagingSize] [varchar](500) NULL,
  [Halaal] [int] NULL,
  [OriginCountry] [int] NULL,
  [SellingPrice] [varchar](50) NULL,
  [SOQuantity] [varchar](50) NULL,
  [ContainerNo] [varchar](500) NULL,
  [ETA] [datetime] NULL,
  [StockID] [bigint] NULL,
  [Available] [varchar](50) NULL,
  [OnOffer] [varchar](50) NULL,
  [Delivered] [varchar](50) NULL,
  [ExStore] [varchar](50) NULL,
  [Transferred] [varchar](50) NULL,
  [CustomerCode] [varchar](500) NULL,
  [CustomerName] [varchar](5000) NULL,
  CONSTRAINT [PK_UnsoldReport] PRIMARY KEY CLUSTERED ([UnsoldReportID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO