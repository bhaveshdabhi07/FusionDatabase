CREATE TABLE [dbo].[PaymentTypeDetail] (
  [PaymentTypeID] [int] IDENTITY,
  [PaymentType] [varchar](500) NULL,
  [Header] [varchar](5000) NULL,
  [Summary] [nvarchar](max) NULL,
  [Logo] [varchar](5000) NULL,
  [IsDocUpload] [bit] NULL,
  [IsVisible] [bit] NULL,
  CONSTRAINT [PK_PaymentTypeDetail] PRIMARY KEY CLUSTERED ([PaymentTypeID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO