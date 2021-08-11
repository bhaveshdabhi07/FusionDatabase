CREATE TABLE [dbo].[B2BDeliveryAddresses] (
  [AddressID] [int] IDENTITY,
  [ClientID] [int] NULL,
  [Address] [nvarchar](max) NULL,
  CONSTRAINT [PK_B2BDeliveryAddresses] PRIMARY KEY CLUSTERED ([AddressID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO