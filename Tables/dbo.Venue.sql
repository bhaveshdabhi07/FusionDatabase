CREATE TABLE [dbo].[Venue] (
  [VenueID] [int] IDENTITY NOT FOR REPLICATION,
  [VenueName] [varchar](100) NULL,
  [Address] [varchar](50) NULL,
  [CostExVat] [money] NULL,
  [Capacity] [int] NULL,
  [Venue] [varchar](50) NULL,
  [EntityContactID] [int] NULL,
  [Type] [varchar](50) NULL,
  [City] [varchar](50) NULL,
  [Region] [varchar](50) NULL,
  [Country] [varchar](50) NULL,
  CONSTRAINT [PK_Venue] PRIMARY KEY CLUSTERED ([VenueID])
)
ON [PRIMARY]
GO