CREATE TABLE [dbo].[StaffOnboardAddress] (
  [StaffOnboardAddressID] [int] IDENTITY,
  [StaffDetailID] [int] NULL,
  [AddressType] [varchar](250) NULL,
  [Address1] [varchar](250) NULL,
  [Address2] [varchar](250) NULL,
  [Address3] [varchar](250) NULL,
  [City] [varchar](250) NULL,
  [Region] [varchar](250) NULL,
  [Code] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [Municipality] [varchar](1000) NULL,
  CONSTRAINT [PK_StaffOnboardAddress] PRIMARY KEY CLUSTERED ([StaffOnboardAddressID])
)
ON [PRIMARY]
GO