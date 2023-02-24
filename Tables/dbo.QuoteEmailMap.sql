CREATE TABLE [dbo].[QuoteEmailMap] (
  [QuoteMapID] [bigint] IDENTITY,
  [QuoteID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  [FromSniffer] [varchar](100) NULL,
  CONSTRAINT [QuoteEmailMap_pk] PRIMARY KEY CLUSTERED ([QuoteMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO