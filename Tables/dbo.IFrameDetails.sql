CREATE TABLE [dbo].[IFrameDetails] (
  [IFrameID] [int] IDENTITY,
  [Description] [varchar](500) NULL,
  [URL] [varchar](1000) NULL,
  [PassRecordID] [bit] NULL,
  [Module] [varchar](50) NULL,
  CONSTRAINT [PK_IFrameDetails] PRIMARY KEY CLUSTERED ([IFrameID])
)
ON [PRIMARY]
GO