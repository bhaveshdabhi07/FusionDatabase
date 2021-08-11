CREATE TABLE [dbo].[AddressLink] (
  [AddressLinkID] [int] IDENTITY,
  [CountryID] [int] NULL,
  [CodeID] [int] NULL,
  [RegionID] [int] NULL,
  [CityID] [int] NULL,
  [Code] [varchar](50) NULL,
  CONSTRAINT [PK_AddressLink] PRIMARY KEY CLUSTERED ([AddressLinkID])
)
ON [PRIMARY]
GO