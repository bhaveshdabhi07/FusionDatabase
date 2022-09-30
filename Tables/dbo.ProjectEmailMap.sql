CREATE TABLE [dbo].[ProjectEmailMap] (
  [ProjectMapID] [bigint] IDENTITY,
  [ProjectID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  CONSTRAINT [ProjectEmailMap_pk] PRIMARY KEY CLUSTERED ([ProjectMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO