CREATE TABLE [dbo].[EntityContactAddress] (
  [EntityContactAddressID] [int] IDENTITY,
  [EntityContactID] [int] NOT NULL,
  [AddressType] [varchar](250) NULL,
  [Address1] [varchar](250) NULL,
  [Address2] [varchar](250) NULL,
  [Address3] [varchar](250) NULL,
  [City] [varchar](250) NULL,
  [Region] [varchar](250) NULL,
  [Code] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [State] [varchar](250) NULL,
  CONSTRAINT [PK_EntityContactAddress] PRIMARY KEY CLUSTERED ([EntityContactAddressID])
)
ON [PRIMARY]
GO