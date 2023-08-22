CREATE TABLE [dbo].[OnBoardEmailMap] (
  [OnBoardMapID] [bigint] IDENTITY,
  [OnBoardID] [bigint] NULL,
  [EmailID] [varchar](max) NULL,
  [DateRecieved] [datetime] NULL,
  [ReplySent] [bit] NULL,
  [FromSniffer] [varchar](100) NULL,
  CONSTRAINT [PK_OnBoardEmailMap] PRIMARY KEY CLUSTERED ([OnBoardMapID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO