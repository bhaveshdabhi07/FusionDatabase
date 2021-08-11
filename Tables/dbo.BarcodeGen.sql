CREATE TABLE [dbo].[BarcodeGen] (
  [BarcodeID] [int] IDENTITY,
  [OrderNo] [varchar](50) NULL,
  [DocNo] [bigint] NULL,
  [Isdone] [bit] NULL,
  [BarcodePath] [varchar](300) NULL,
  [DocType] [char](10) NULL,
  [IsPrint] [bit] NULL,
  [BarcodeImage] [image] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO