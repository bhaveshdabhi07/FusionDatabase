CREATE TABLE [dbo].[AccDocumentSetup] (
  [DivisionID] [int] NOT NULL,
  [CoRegNo] [varchar](100) NULL,
  [VatRegNo] [varchar](100) NULL,
  [Terms] [varchar](500) NULL,
  [Banking] [varchar](500) NULL,
  [Footer] [varchar](500) NULL,
  [LogoPath] [varchar](500) NULL,
  [Prefix] [varchar](50) NULL,
  [URL] [varchar](255) NULL,
  [EmailBody] [varchar](4000) NULL,
  [SeperateDocNo] [bit] NULL,
  [ContactDetails] [varchar](4000) NULL,
  [Emails] [nvarchar](50) NULL,
  [Telephone] [nvarchar](50) NULL,
  [Faxno] [nvarchar](50) NULL,
  [NoOfRowsToPad] [nvarchar](50) NULL,
  [LogoPathCall] [varchar](500) NULL,
  [DivDeliveryAddress1] [varchar](300) NULL,
  [DivDeliveryAddress2] [varchar](50) NULL,
  [DivDeliveryAddress3] [varchar](50) NULL,
  [StatementBody] [varchar](5000) NULL,
  [ProductImage] [image] NULL,
  [DivDeliveryAddressCode] [varchar](4) NULL,
  [TaxReferenceNo] [varchar](50) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO