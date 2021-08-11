CREATE TABLE [dbo].[QuoteStationary] (
  [QuoteStationaryID] [int] IDENTITY,
  [QuoteID] [bigint] NULL,
  [StationaryID] [int] NULL,
  [Description] [nvarchar](max) NULL,
  CONSTRAINT [PK_QuoteStationary] PRIMARY KEY CLUSTERED ([QuoteStationaryID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO