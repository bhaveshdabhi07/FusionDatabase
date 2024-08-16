CREATE TABLE [dbo].[TripLink] (
  [TripLinkID] [int] IDENTITY,
  [LineID] [bigint] NULL,
  [DocID] [bigint] NULL,
  [DocType] [varchar](255) NULL,
  [TripID] [int] NULL,
  PRIMARY KEY CLUSTERED ([TripLinkID])
)
ON [PRIMARY]
GO