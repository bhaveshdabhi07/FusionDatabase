CREATE TABLE [dbo].[StaffAddress] (
  [StaffAddressID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [AddressType] [varchar](250) NULL,
  [Address1] [varchar](250) NULL,
  [Address2] [varchar](250) NULL,
  [Address3] [varchar](250) NULL,
  [City] [varchar](250) NULL,
  [Region] [varchar](250) NULL,
  [Code] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [State] [varchar](250) NULL,
  [TempID] [varchar](250) NULL,
  [UnitComplete] [varchar](max) NULL,
  CONSTRAINT [PK_StaffAddress] PRIMARY KEY CLUSTERED ([StaffAddressID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO