CREATE TABLE [dbo].[AccomodationType] (
  [AccommodationTypeID] [int] IDENTITY,
  [StockType] [int] NULL,
  [Skill] [varchar](50) NULL,
  [SKillText] [varchar](500) NULL,
  CONSTRAINT [PK_AccomodationType] PRIMARY KEY CLUSTERED ([AccommodationTypeID])
)
ON [PRIMARY]
GO