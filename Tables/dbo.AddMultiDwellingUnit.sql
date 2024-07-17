CREATE TABLE [dbo].[AddMultiDwellingUnit] (
  [ID] [int] IDENTITY,
  [FriendlyName] [varchar](200) NULL,
  [GeoLocation] [geography] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO