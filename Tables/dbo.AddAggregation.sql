CREATE TABLE [dbo].[AddAggregation] (
  [ID] [int] IDENTITY,
  [FriendlyName] [varchar](200) NULL,
  [GeoRegionBoundry] [geography] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO