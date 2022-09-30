CREATE TABLE [dbo].[JobEmailMap] (
  [JobMapID] [bigint] IDENTITY,
  [JobID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  CONSTRAINT [JobEmailMap_pk] PRIMARY KEY CLUSTERED ([JobMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO