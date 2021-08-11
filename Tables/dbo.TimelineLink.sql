CREATE TABLE [dbo].[TimelineLink] (
  [DocLinkID] [bigint] IDENTITY,
  [OriginDoc] [varchar](500) NULL,
  [OriginDocID] [bigint] NULL,
  [NewDoc] [varchar](500) NULL,
  [NewDocID] [bigint] NULL,
  PRIMARY KEY CLUSTERED ([DocLinkID])
)
ON [PRIMARY]
GO