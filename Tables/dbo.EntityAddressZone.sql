CREATE TABLE [dbo].[EntityAddressZone] (
  [EntityAddressZoneID] [int] IDENTITY,
  [ZoneName] [varchar](1000) NULL,
  [DivisionID] [int] NULL,
  [Monday] [bit] NULL,
  [Tuesday] [bit] NULL,
  [Wednesday] [bit] NULL,
  [Thursday] [bit] NULL,
  [Friday] [bit] NULL,
  [Saturday] [bit] NULL,
  [Sunday] [bit] NULL,
  CONSTRAINT [PK_EntityAddressZone] PRIMARY KEY CLUSTERED ([EntityAddressZoneID])
)
ON [PRIMARY]
GO