CREATE TABLE [dbo].[DealEmailMap] (
  [DealMapID] [bigint] IDENTITY,
  [DealID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  CONSTRAINT [DealEmailMap_pk] PRIMARY KEY CLUSTERED ([DealMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO